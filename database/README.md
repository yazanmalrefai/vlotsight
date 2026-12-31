# VoltSight database

PostgreSQL. The backend maps these tables with EF Core and never changes the structure itself.

## New database

Create an empty database named `voltsight`, then run these files in this order in the pgAdmin Query Tool:

| Order | File                                             | What it does                                            |
| ----- | ------------------------------------------------ | ------------------------------------------------------- |
| 1     | `database/create_voltsight_schema.sql`           | Tables, rules, customer categories, 2022 tariff (draft) |
| 2     | `backend/database/seed_reference_data.sql`       | Governorates and electricity companies                  |
| 3     | `backend/database/activate_tariff_2022.sql`      | Activates the tariff, so bills can be calculated        |
| 4     | `backend/database/register_forecast_model.sql`   | Activates the forecast model                            |
| 5     | `backend/database/seed_appliance_references.sql` | Optional: 19 typical appliances to compare with (FR-23) |
| 6     | `backend/database/seed_demo_users.sql`           | Optional, development only: 1 admin and 2 demo users    |

## Database that already exists

| File                                      | When                                                                            |
| ----------------------------------------- | ------------------------------------------------------------------------------- |
| `database/create_voltsight_schema.sql`    | Run again once: adds the new table `device_token`                              |
| `database/remove_demo_budget_trigger.sql` | If the old script `automate_demo_budget_alerts` was used                        |
| `backend/database/remove_meter_device.sql` | Optional: removes the table `meter_device`, which is no longer used               |
| Files 2 to 5 above                        | If they were not run yet                                                        |

All of these are safe to run again.

## Demo and check scripts

| File                                     | What it does                                                   |
| ---------------------------------------- | -------------------------------------------------------------- |
| `create_demo_budget_alert.sql`           | Creates a budget alert for a simulated meter, like the backend |
| `show_demo_bill_forecast.sql`            | Newest forecasts of simulated meters                           |
| `show_demo_bill_forecast_with_range.sql` | The same, with lowest and highest kWh                          |
| `list_meters_with_customer_details.sql`  | All meters with owner, governorate and company                 |
