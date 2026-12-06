# Changelog

## v1.12.0 - 2026-12-06

- The `calendar` module gains the `to_rfc3339_full_date` and
  `parse_rfc3339_full_date` functions.

## v1.11.0 - 2026-09-19

- The `calendar` module gains the `DayOfWeek` type.
- The calendar module gains the `day_of_week` function.

## v1.10.0 - 2026-08-13

- The `duration` module gains the `subtract` function.

## v1.9.0 - 2026-08-13

- The `timestamp` module gains the `to_http_date` and `parse_http_date`
  functions.

## v1.8.0 - 2026-03-26

- The `timestamp` module gains the `subtract` function.

## v1.7.0 - 2026-01-19

- The `duration` module gains the `to_milliseconds` function.

## v1.6.0 - 2025-11-18

- Fixed a bug where the `duration.to_iso8601_string` returned an invalid value
  for a duration of `0` seconds.
- The `timestamp` module gains the `unix_epoch` constant.

## v1.5.0 - 2025-11-01

- The `calendar` module gains the `naive_date_compare` function.

## v1.4.0 - 2025-07-15

- RFC3339 timestamps with a space between the date and the time can now be
  parsed.

## v1.3.0 - 2025-07-10

- The `calendar` module gains the `is_leap_year`, `is_valid_time_of_day` and
  `is_valid_date` functions.

## v1.2.0 - 2025-04-20

- Fixed a bug where the `milliseconds` function could return an incorrect value
  for negative numbers.
- The `duration` module gains the `Unit` type and the `approximate`, `minutes`
  and `hours` functions.
- The `calendar` module gains the `month_to_int` and `month_from_int`
  functions.

## v1.1.0 - 2025-03-29

- The `calendar` module gains the `month_to_string` function.

## v1.0.0 - 2025-03-05

## v1.0.0-rc2 - 2025-02-05

- Fixed 2 bugs with time-zone offset handling.

## v1.0.0-rc1 - 2025-02-03

- Initial release, with the timestamp, calendar, and duration modules.
