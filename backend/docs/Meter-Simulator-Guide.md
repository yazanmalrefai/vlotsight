# VoltSight meter simulator: how it works

The simulator plays the role of smart meters. **Every registered meter gets a reading every 30 seconds.** There is no key and nothing to set up.

## 1. Run it

```powershell
cd "C:\Users\yazan\OneDrive\Desktop\Voltsight\backend"
dotnet run --project voltsight --urls "http://0.0.0.0:7074"
```

This starts the backend, and the backend starts the simulator. Both write in the same window:

```
Meter simulator started. It sends readings to http://localhost:7074.
2 registered meter(s).
Meter 1: 19386.011 kWh. Alerts: 0.
Meter 2: 16530.009 kWh. Alerts: 0.
```

Ctrl+C stops both. If the backend is closed by force, the simulator notices and stops too.

## 2. What happens

```
Flutter app                  Backend (voltsight)              Simulator
-----------                  -------------------              ---------
Register a meter  ---------> saves the meter
                                                 <----------  every 30 s: which meters exist?
                             all meters + last reading ---->
                                                              last reading + use since then
                                                 <----------  new reading of each meter
                             saves it, then updates the
                             consumption, bill and alerts
Opens a screen    <--------- new numbers
```

1. The user registers a meter in the app (`POST /api/meters`). Nothing else is needed.
2. Every 30 seconds the simulator asks the backend for **all** registered meters, so a new meter is included at the next round, without a restart.
3. For each meter it calculates the new number: `last reading + electricity used since then`.
4. It sends the number. The backend checks it, saves it, and updates the consumption, the bill, the forecast and the alerts.

## 3. The numbers

| Case                          | What the simulator does                                                              |
| ----------------------------- | ------------------------------------------------------------------------------------ |
| New meter without readings    | Starts at a random number between 10,000 and 20,000 kWh                              |
| Meter with readings           | Continues from its newest reading in the database                                    |
| Backend and simulator were off | The first reading contains all the use of that time; the backend spreads it over the days |
| A reading could not be sent   | The next one contains its use, so nothing is lost                                    |

The use follows a normal home: low at night, highest in the evening, more in summer, winter and at the weekend. With the profile `TYPICAL` it is about 370 kWh a month, so one reading adds only about 0.002 to 0.01 kWh. This is correct.

## 4. Status in the app

| Status    | Meaning                                   |
| --------- | ----------------------------------------- |
| `WAITING` | Registered, no reading yet                |
| `ONLINE`  | The newest reading is at most 2 minutes old |
| `OFFLINE` | No reading for more than 2 minutes        |

## 5. Settings

In `VoltsightReadingMeterSimulator/appsettings.json`, section `Simulator`:

| Setting           | Value     | Meaning                                                                    |
| ----------------- | --------- | -------------------------------------------------------------------------- |
| `IntervalSeconds` | `30`      | Seconds between two readings (5 to 3600)                                   |
| `Profile`         | `TYPICAL` | Use of every home: `LOW` (150 kWh a month), `TYPICAL` (370) or `HIGH` (700) |
| `ServerUrl`       | port 5254 | Only used when the simulator is started alone. The backend sends its own address |

To run the backend **without** the simulator, add `--MeterSimulator:AutoStart=false` to the command.

The simulator starts by itself only in Development, which is what `dotnet run` uses.

## 6. Endpoints

| Method | Path                                    | Who calls it | Purpose                               |
| ------ | --------------------------------------- | ------------ | ------------------------------------- |
| GET    | `/api/device/meters`                    | Simulator    | All registered meters, newest reading |
| POST   | `/api/device/meters/{meterId}/readings` | Simulator    | Send readings                         |
| GET    | `/api/meters/{meterId}/device`          | App          | Status of the meter                   |

**Security:** without a key, the two simulator endpoints accept calls **only from the same computer as the backend**. Any other computer or phone gets `403`. So the simulator must run on the backend's computer. Do not put the backend behind a proxy on the same computer without changing this check: all calls would then look local. The check is in `voltsight/Extensions/LocalOnlyAttribute.cs`.

## 7. Where the code is

| File                                                              | Job                                                   |
| ----------------------------------------------------------------- | ----------------------------------------------------- |
| `voltsight/Services/MeterSimulatorLauncher.cs`                    | Starts and stops the simulator with the backend       |
| `voltsight/Controllers/DeviceMetersController.cs`                 | The two simulator endpoints                           |
| `voltsigtInfra/Services/ReadingService.Device.cs`                 | Lists the meters, checks and saves the readings       |
| `VoltsightReadingMeterSimulator/Services/SimulatorWorker.cs`      | The 30-second loop                                    |
| `VoltsightReadingMeterSimulator/Services/MeterSimulator.cs`       | Calculates and sends the next reading of each meter   |
| `VoltsightReadingMeterSimulator/Services/HouseholdUsageModel.cs`  | How much a home uses, hour by hour                    |
| `VoltsightReadingMeterSimulator/Services/ParentProcessWatcher.cs` | Stops the simulator when the backend has stopped      |

## 8. What changed

- **Removed:** the device key, `meters.json`, the "Connect the simulator", "Create a new key" and "Disconnect" buttons, and the endpoints `POST /api/meters/{id}/device/key`, `DELETE /api/meters/{id}/device` and `POST /api/device/readings`.
- **Interval:** from minutes to 30 seconds.
- **Demo history:** it can now be filled after the simulator has started. The past days are put before the first reading.
- **Database:** nothing to run. The table `meter_device` is no longer used; `backend/database/remove_meter_device.sql` removes it if you want.

## 9. Good to know

- One meter creates 2,880 readings a day, about 86,000 a month. In a test with 86,400 saved readings, saving one more took about half a second. Meters are sent one after another, so with many meters or many months of data, raise `IntervalSeconds` or delete old demo data.
- To show a meter replacement (FR-10), run this in `VoltsightReadingMeterSimulator` while the backend is running. Meter 1 then starts again at 5 kWh:

  ```powershell
  dotnet run --no-build -- replace 1 5 --Simulator:ServerUrl=http://localhost:7074
  ```

| Problem                                | Solution                                                                        |
| -------------------------------------- | ------------------------------------------------------------------------------- |
| `0 registered meter(s)`                | Register a meter in the app                                                     |
| `The meters could not be loaded`       | The backend cannot answer; look at the error above it, usually the database     |
| `file is locked` when building         | The backend is still running in another window. Stop it with Ctrl+C              |
| The app shows `OFFLINE`                | The backend or the simulator is not running                                     |
