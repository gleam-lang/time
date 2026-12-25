//// This module is for working with the Gregorian calendar, established by
//// Pope Gregory XIII in 1582!
////
//// ## When should you use this module?
////
//// > **tldr:** You probably want to use [`gleam/time/timestamp`](./timestamp.html)
//// > instead!
////
//// Calendar time is difficult to work with programmatically, it is the source
//// of most time-related bugs in software. Compared to _epoch time_, which the
//// `gleam/time/timestamp` module uses, there are many disadvantages to
//// calendar time:
////
//// - They are ambiguous if you don't know what time-zone is being used.
////
//// - A time-zone database is required to understand calendar time even when
////   you have the time zone. These are large and your program has to
////   continously be updated as new versions of the database are published.
////
//// - The type permits invalid states. e.g. `days` could be set to the number
////   32, but this should not be possible!
////
//// - There is not a single unique canonical value for each point in time,
////   thanks to time zones. Two different `Date` + `TimeOfDay` value pairs
////   could represent the same point in time. This means that you can't check
////   for time equality with `==` when using calendar types.
////
//// - They are computationally complex, using a more memory to represent and
////   requiring a lot more CPU time to manipulate.
////
//// There are also advantages to calendar time:
////
//// - Calendar time is how human's talk about time, so if you want to show a
////   time or take a time from a human user then calendar time will make it
////   easier for them.
////
//// - They can represent more abstract time periods such as "New Year's Day".
////   This may seem like an exact window of time at first, but really the
////   definition of "New Year's Day" is more fuzzy than that. When it starts
////   and ends will depend where in the world you are, so if you want to refer
////   to a day as a global concept instead of a fixed window of time for that
////   day in a specific location, then calendar time can represent that.
////
//// So when should you use calendar time? These are our recommendations:
////
//// - Default to `gleam/time/timestamp`, which is epoch time. It is
////   unambiguous, efficient, and significantly less likely to result in logic
////   bugs.
////
//// - When writing time to a database or other data storage use epoch time,
////   using whatever epoch format it supports. For example, PostgreSQL
////   `timestamp` and `timestampz` are both epoch time, and `timestamp` is
////   preferred as it is more straightforward to use as your application is
////   also using epoch time.
////
//// - When communicating with other computer systems continue to use epoch
////   time. For example, when sending times to another program you could
////   encode time as UNIX timestamps (seconds since 00:00:00 UTC on 1 January
////   1970).
////
//// - When communicating with humans use epoch time internally, and convert
////   to-and-from calendar time at the last moment, when iteracting with the
////   human user. It may also help the users to also show the time as a fuzzy
////   duration from the present time, such as "about 4 days ago".
////
//// - When representing "fuzzy" human time concepts that don't exact periods
////   in time, such as "one month" (varies depending on which month, which
////   year, and in which time zone) and "Christmas Day" (varies depending on
////   which year and time zone) then use calendar time.
////
//// Any time you do use calendar time you should be extra careful! It is very
//// easy to make mistake with. Avoid it where possible.
////
//// ## Time zone offsets
////
//// This package includes the `utc_offset` value and the `local_offset`
//// function, which are the offset for the UTC time zone and get the time
//// offset the computer running the program is configured to respectively.
////
//// If you need to use other offsets in your program then you will need to get
//// them from somewhere else, such as from a package which loads the
//// [IANA Time Zone Database](https://www.iana.org/time-zones), or from the
//// website visitor's web browser, which your frontend can send for you.
////
//// ## Use in APIs
////
//// If you are making an API such as a HTTP JSON API you are encouraged to use
//// Unix timestamps instead of calendar times.

import gleam/bool
import gleam/int
import gleam/order.{type Order}
import gleam/result
import gleam/string
import gleam/time/duration

/// The Gregorian calendar date. Ambiguous without a time zone.
///
/// Prefer to represent your time using the `Timestamp` type, and convert it
/// only to calendar types when you need to display them. See the documentation
/// for this module for more information.
///
pub type Date {
  Date(year: Int, month: Month, day: Int)
}

/// The time of day. Ambiguous without a date and time zone.
///
pub type TimeOfDay {
  TimeOfDay(hours: Int, minutes: Int, seconds: Int, nanoseconds: Int)
}

/// The 7 days of the week.
pub type DayOfWeek {
  Monday
  Tuesday
  Wednesday
  Thursday
  Friday
  Saturday
  Sunday
}

/// The 12 months of the year.
pub type Month {
  January
  February
  March
  April
  May
  June
  July
  August
  September
  October
  November
  December
}

/// The offset for the [Coordinated Universal Time (UTC)](https://en.wikipedia.org/wiki/Coordinated_Universal_Time)
/// time zone.
///
/// The utc zone has no time adjustments, it is always zero. It never observes
/// daylight-saving time and it never shifts around based on political
/// restructuring.
///
pub const utc_offset = duration.empty

/// Get the offset for the computer's currently configured time zone.
///
/// Note this may not be the time zone that is correct to use for your user.
/// For example, if you are making a web application that runs on a server you
/// want _their_ computer's time zone, not yours.
///
/// This is the _current local_ offset, not the current local time zone. This
/// means that while it will result in the expected outcome for the current
/// time, it may result in unexpected output if used with other timestamps. For
/// example: a timestamp that would locally be during daylight savings time if
/// is it not currently daylight savings time when this function is called.
///
pub fn local_offset() -> duration.Duration {
  duration.seconds(local_time_offset_seconds())
}

@external(erlang, "gleam_time_ffi", "local_time_offset_seconds")
@external(javascript, "../../gleam_time_ffi.mjs", "local_time_offset_seconds")
fn local_time_offset_seconds() -> Int

/// Returns the English name for a month.
///
/// # Examples
///
/// ```gleam
/// month_to_string(April)
/// // -> "April"
/// ```
pub fn month_to_string(month: Month) -> String {
  case month {
    January -> "January"
    February -> "February"
    March -> "March"
    April -> "April"
    May -> "May"
    June -> "June"
    July -> "July"
    August -> "August"
    September -> "September"
    October -> "October"
    November -> "November"
    December -> "December"
  }
}

/// Returns the number for the month, where January is 1 and December is 12.
///
/// # Examples
///
/// ```gleam
/// month_to_int(January)
/// // -> 1
/// ```
pub fn month_to_int(month: Month) -> Int {
  case month {
    January -> 1
    February -> 2
    March -> 3
    April -> 4
    May -> 5
    June -> 6
    July -> 7
    August -> 8
    September -> 9
    October -> 10
    November -> 11
    December -> 12
  }
}

/// Returns the month for a given number, where January is 1 and December is 12.
///
/// # Examples
///
/// ```gleam
/// month_from_int(1)
/// // -> Ok(January)
/// ```
pub fn month_from_int(month: Int) -> Result(Month, Nil) {
  case month {
    1 -> Ok(January)
    2 -> Ok(February)
    3 -> Ok(March)
    4 -> Ok(April)
    5 -> Ok(May)
    6 -> Ok(June)
    7 -> Ok(July)
    8 -> Ok(August)
    9 -> Ok(September)
    10 -> Ok(October)
    11 -> Ok(November)
    12 -> Ok(December)
    _ -> Error(Nil)
  }
}

/// Checks if a given date is valid.
///
/// This function properly accounts for leap years when validating February days.
/// A leap year occurs every 4 years, except for years divisible by 100,
/// unless they are also divisible by 400.
///
/// # Examples
///
/// ```gleam
/// is_valid_date(Date(2023, April, 15))
/// // -> True
/// ```
///
/// ```gleam
/// is_valid_date(Date(2023, April, 31))
/// // -> False
/// ```
///
/// ```gleam
/// is_valid_date(Date(2024, February, 29))
/// // -> True (2024 is a leap year)
/// ```
///
pub fn is_valid_date(date: Date) -> Bool {
  let Date(year:, month:, day:) = date
  case day < 1 {
    True -> False
    False ->
      case month {
        January | March | May | July | August | October | December -> day <= 31
        April | June | September | November -> day <= 30
        February -> {
          let max_february_days = case is_leap_year(year) {
            True -> 29
            False -> 28
          }
          day <= max_february_days
        }
      }
  }
}

/// Determines if a given year is a leap year.
///
/// A leap year occurs every 4 years, except for years divisible by 100,
/// unless they are also divisible by 400.
///
/// # Examples
///
/// ```gleam
/// is_leap_year(2024)
/// // -> True
/// ```
///
/// ```gleam
/// is_leap_year(2023)
/// // -> False
/// ```
///
pub fn is_leap_year(year: Int) -> Bool {
  case year % 400 == 0 {
    True -> True
    False ->
      case year % 100 == 0 {
        True -> False
        False -> year % 4 == 0
      }
  }
}

/// Checks if a time of day is valid.
///
/// Validates that hours are 0-23, minutes are 0-59, seconds are 0-59,
/// and nanoseconds are 0-999,999,999.
///
/// # Examples
///
/// ```gleam
/// is_valid_time_of_day(TimeOfDay(12, 30, 45, 123456789))
/// // -> True
/// ```
///
pub fn is_valid_time_of_day(time: TimeOfDay) -> Bool {
  let TimeOfDay(hours:, minutes:, seconds:, nanoseconds:) = time

  hours >= 0
  && hours <= 23
  && minutes >= 0
  && minutes <= 59
  && seconds >= 0
  && seconds <= 59
  && nanoseconds >= 0
  && nanoseconds <= 999_999_999
}

/// Naively compares two dates without any time zone information, returning an
/// order.
///
/// ## Correctness
///
/// This function compares dates without any time zone information, only using
/// the rules for the gregorian calendar. This is typically sufficient, but be
/// aware that in reality some time zones will change their calendar date
/// occasionally. This can result in days being skipped, out of order, or
/// happening multiple times.
///
/// If you need real-world correct time ordering then use the
/// `gleam/time/timestamp` module instead.
///
pub fn naive_date_compare(one: Date, other: Date) -> Order {
  int.compare(one.year, other.year)
  |> order.lazy_break_tie(fn() {
    int.compare(month_to_int(one.month), month_to_int(other.month))
  })
  |> order.lazy_break_tie(fn() { int.compare(one.day, other.day) })
}

/// Returns the day of the week of the given date in the gregorian calendar.
///
pub fn day_of_week(date: Date) -> DayOfWeek {
  // Ported from
  // https://github.com/erlang/otp/blob/OTP-29.0.6/lib/stdlib/src/calendar.erl#L289

  // The erlang implementation didn't implement it as a regular `mod` (% in
  // Gleam), but as a function that repeatedly applies the mod until the result
  // is positive. So I did the same!
  case mod_7(date_to_gregorian_days(date) + 5) {
    0 -> Monday
    1 -> Tuesday
    2 -> Wednesday
    3 -> Thursday
    4 -> Friday
    5 -> Saturday
    _ -> Sunday
  }
}

/// Returns the English name for a day of the week.
///
/// # Examples
///
/// ```gleam
/// day_of_week_to_string(Monday)
/// // -> "Monday"
/// ```
pub fn day_of_week_to_string(day: DayOfWeek) -> String {
  case day {
    Monday -> "Monday"
    Tuesday -> "Tuesday"
    Wednesday -> "Wednesday"
    Thursday -> "Thursday"
    Friday -> "Friday"
    Saturday -> "Saturday"
    Sunday -> "Sunday"
  }
}

fn mod_7(n) {
  case n % 7 {
    r if r < 0 -> mod_7(r + 7)
    r -> r
  }
}

/// The days in March, April, May, June, and July.
const days_per_5_months = 153

/// Days in 400 years.
const days_per_era = 146_097

/// The number of gregorian days from January 1st year 0, to March 1st year 0.
const march_1_year_0 = 60

const years_per_era = 400

const months_per_cycle = 5

const days_per_year = 365

/// Computes the number of days starting from year 0, January 1st.
///
fn date_to_gregorian_days(date: Date) -> Int {
  // Neri-Schneider algorithm ported from
  // https://github.com/erlang/otp/blob/OTP-29.0.6/lib/stdlib/src/calendar.erl#L239
  let Date(year:, month:, day:) = date

  // Shift the year and month so march is the first month to simplify leap year
  // handling.
  let month = month_to_int(month)
  let year = case month <= 2 {
    True -> year - 1
    False -> year
  }
  let month = case month > 2 {
    True -> month - 3
    False -> month + 9
  }

  let era = case year >= 0 {
    True -> year / years_per_era
    False -> { year - 399 } / years_per_era
  }

  let year_of_era = year - era * years_per_era

  let day_of_year =
    { days_per_5_months * month + 2 } / months_per_cycle + day - 1

  let day_of_era =
    { days_per_year * year_of_era }
    + { year_of_era / 4 }
    - { year_of_era / 100 }
    + day_of_year

  era * days_per_era + day_of_era + march_1_year_0
}

/// Parse a [RFC 3339 formatted full-date string][spec]. That is, `yyyy-mm-dd`.
///
/// [spec]: https://datatracker.ietf.org/doc/html/rfc3339#section-5.6
///
/// ```gleam
/// assert calendar.parse_rfc3339_full_date("2004-11-25")
///   == Ok(calendar.Date(year: 2004, month: calendar.November, day: 25))
/// ```
///
/// Invalid dates will return an error.
///
/// ```gleam
/// assert calendar.parse_rfc3339_full_date("2004-13-00") == Error(Nil)
/// ```
///
/// RFC 3339 specifies that the year must be 4 digits, so other years will
/// return an error. Future versions may relax this constraint and permit
/// earlier or later dates.
///
/// ```gleam
/// assert calendar.parse_rfc3339_full_date("999-01-01") == Error(Nil)
/// ```
///
pub fn parse_rfc3339_full_date(input: String) -> Result(Date, Nil) {
  use <- bool.guard(
    when: string.code_unit_size(input) != 10,
    return: Error(Nil),
  )
  case <<input:utf8>> {
    <<y1, y2, y3, y4, "-", m1, m2, "-", d1, d2>>
      if { y1 >= 48 && y1 <= 57 }
      && { y2 >= 48 && y2 <= 57 }
      && { y3 >= 48 && y3 <= 57 }
      && { y4 >= 48 && y4 <= 57 }
      && { m1 >= 48 && m1 <= 57 }
      && { m2 >= 48 && m2 <= 57 }
      && { d1 >= 48 && d1 <= 57 }
      && { d2 >= 48 && d2 <= 57 }
    -> {
      let year =
        { y1 - 48 } * 1000 + { y2 - 48 } * 100 + { y3 - 48 } * 10 + y4 - 48
      let month = { m1 - 48 } * 10 + m2 - 48
      let day = { d1 - 48 } * 10 + d2 - 48
      use month <- result.try(month_from_int(month))
      let date = Date(year:, month:, day:)
      case is_valid_date(date) {
        True -> Ok(date)
        False -> Error(Nil)
      }
    }
    _ -> Error(Nil)
  }
}

/// Render a [RFC 3339 formatted fill-date string][spec]. That is, `yyyy-mm-dd`.
///
/// ```gleam
/// let date = calendar.Date(year: 2004, month: calendar.November, day: 25)
/// assert calendar.to_rfc3339_full_date(date) == "2004-11-25"
/// ```
///
/// RFC 3339 specifies that the year must be 4 digits, so dates with negative
/// years or with years greater than 9999 will produce strings that cannot be
/// parsed by `parse_rfc3339_full_date`.
///
pub fn to_rfc3339_full_date(date: Date) -> String {
  case date.year {
    -0 -> "0000"
    year if year < 0 -> "-" <> n4(0 - year)
    year -> n4(year)
  }
  <> "-"
  <> n2(month_to_int(date.month))
  <> "-"
  <> n2(date.day)
}

fn n2(number: Int) -> String {
  case number < 10 {
    True -> "0" <> int.to_string(number)
    False -> int.to_string(number)
  }
}

fn n4(number: Int) -> String {
  case Nil {
    _ if number < 10 -> "000" <> int.to_string(number)
    _ if number < 100 -> "00" <> int.to_string(number)
    _ if number < 1000 -> "0" <> int.to_string(number)
    _ -> int.to_string(number)
  }
}
