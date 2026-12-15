using System.Globalization;

namespace VoltSight.Infrastructure.Forecasting;

/// <summary>
/// One LightGBM model in its text format: a list of decision trees. The prediction is the sum of one leaf of each tree.
/// Only what our models use is supported; anything else is refused, because it would give wrong numbers.
/// </summary>
public sealed class LightGbmTrees
{
    /// <summary>Objectives whose result is the plain sum of the leaves.</summary>
    private static readonly string[] SupportedObjectives = ["regression", "regression_l1", "quantile"];

    /// <summary>"Numeric comparison, no missing values" in LightGBM's decision_type.</summary>
    private const int PlainComparison = 2;

    /// <summary>A child ≥ 0 is another node; a negative child is the leaf with number ~child.</summary>
    private sealed record Tree(int[] Feature, double[] Threshold, int[] Left, int[] Right, double[] Leaf);

    private readonly List<Tree> _trees = [];

    private LightGbmTrees() { }

    /// <summary>Reads a model. Throws FormatException when it is damaged, not supported, or uses other inputs.</summary>
    public static LightGbmTrees Parse(IEnumerable<string> lines, IReadOnlyList<string> featureNames)
    {
        var model = new LightGbmTrees();
        var header = new Dictionary<string, string>();
        var section = header;
        var isComplete = false;

        foreach (var line in lines.Select(l => l.Trim()))
        {
            isComplete = line == "end of trees";
            if (isComplete || line.StartsWith("Tree="))
            {
                // A new section starts, so the one before it is complete.
                if (section == header)
                    CheckHeader(header, featureNames);
                else
                    model._trees.Add(ReadTree(section, featureNames.Count));
                section = [];
            }
            if (isComplete)
                break;

            var parts = line.Split('=', 2);
            if (parts.Length == 2)
                section[parts[0]] = parts[1];
        }

        if (!isComplete || model._trees.Count == 0)
            throw new FormatException("The model file is not complete.");
        return model;
    }

    public double Predict(ReadOnlySpan<double> features)
    {
        var sum = 0.0;
        foreach (var tree in _trees)
        {
            var node = 0;
            while (node >= 0)
                node = features[tree.Feature[node]] <= tree.Threshold[node] ? tree.Left[node] : tree.Right[node];
            sum += tree.Leaf[~node];
        }
        return sum;
    }

    private static void CheckHeader(Dictionary<string, string> header, IReadOnlyList<string> featureNames)
    {
        if (Get(header, "num_class") != "1" || Get(header, "num_tree_per_iteration") != "1" || header.ContainsKey("average_output"))
            throw new FormatException("Only models with a single result are supported.");
        if (!SupportedObjectives.Contains(Get(header, "objective")))
            throw new FormatException($"The objective '{header["objective"]}' is not supported.");
        if (Get(header, "feature_names") != string.Join(' ', featureNames))
            throw new FormatException("The model was trained with other inputs.");
    }

    private static Tree ReadTree(Dictionary<string, string> section, int featureCount)
    {
        if (Get(section, "num_cat") != "0" || Get(section, "is_linear") != "0")
            throw new FormatException("Categories and linear trees are not supported.");

        var leaf = Numbers<double>(section, "leaf_value");
        // A tree with one leaf has no nodes. This one always ends in leaf 0.
        if (leaf.Length == 1)
            return new Tree([0], [0], [~0], [~0], leaf);

        var tree = new Tree(
            Numbers<int>(section, "split_feature"), Numbers<double>(section, "threshold"),
            Numbers<int>(section, "left_child"), Numbers<int>(section, "right_child"), leaf);
        var nodes = leaf.Length - 1;
        var decisions = Numbers<int>(section, "decision_type");

        if (new[] { tree.Feature.Length, tree.Threshold.Length, tree.Left.Length, tree.Right.Length, decisions.Length }.Any(n => n != nodes))
            throw new FormatException("A tree has missing values.");
        if (decisions.Any(d => d != PlainComparison))
            throw new FormatException("This kind of decision is not supported.");
        if (tree.Feature.Any(f => f < 0 || f >= featureCount) || !leaf.All(double.IsFinite) || tree.Threshold.Any(double.IsNaN))
            throw new FormatException("A tree has invalid values.");
        // A child always comes after its parent, so following the tree always ends.
        for (var i = 0; i < nodes; i++)
            if (!IsValidChild(tree.Left[i], i, nodes) || !IsValidChild(tree.Right[i], i, nodes))
                throw new FormatException("A tree has invalid branches.");
        return tree;
    }

    private static bool IsValidChild(int child, int parent, int nodes) =>
        child >= 0 ? child > parent && child < nodes : ~child <= nodes;

    private static string Get(Dictionary<string, string> section, string key) =>
        section.TryGetValue(key, out var value) ? value : throw new FormatException($"'{key}' is missing.");

    private static T[] Numbers<T>(Dictionary<string, string> section, string key) where T : ISpanParsable<T> =>
        Get(section, key).Split(' ').Select(x => T.TryParse(x, CultureInfo.InvariantCulture, out var number)
            ? number
            : throw new FormatException($"'{key}' contains '{x}', which is not a number.")).ToArray();
}
