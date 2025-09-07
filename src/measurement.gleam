import birl
import gleam/dynamic/decode
import gleam/erlang/process
import gleam/float
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/io
import gleam/json
import gleam/list
import gleam/order
import gleam/result
import gleam/string

pub fn measurement_to_string(measurement: Measurement) -> String {
  let Measurement(
    timestamp,
    value,
    unit,
    device_name,
    device_location,
    sensor_name,
  ) = measurement
  string.concat([
    "Measurement { timestamp: ",
    birl.to_iso8601(timestamp),
    ", value: ",
    float.to_string(value),
    ", unit: ",
    unit,
    ", device_name: ",
    device_name,
    ", device_location: ",
    device_location,
    ", sensor_name: ",
    sensor_name,
    " }",
  ])
}

pub fn measurements_to_string(measurements: List(Measurement)) -> String {
  measurements
  |> list.map(measurement_to_string)
  |> string.join("\n")
}

pub type Measurement {
  Measurement(
    timestamp: birl.Time,
    value: Float,
    unit: String,
    device_name: String,
    device_location: String,
    sensor_name: String,
  )
}

pub fn measurement_from_json(
  json_string: String,
) -> Result(Measurement, json.DecodeError) {
  let measurement_decoder = {
    use timestamp_str <- decode.field("timestamp", decode.string)
    use value <- decode.field("value", decode.float)
    use unit <- decode.field("unit", decode.string)
    use device_name <- decode.field("device_name", decode.string)
    use device_location <- decode.field("device_location", decode.string)
    use sensor_name <- decode.field("sensor_name", decode.string)
    let assert Ok(ts) = birl.parse(timestamp_str)
    decode.success(Measurement(
      ts,
      value,
      unit,
      device_name,
      device_location,
      sensor_name,
    ))
  }
  json.parse(json_string, measurement_decoder)
}

pub fn measurement_to_json(measurement: Measurement) -> String {
  let Measurement(
    timestamp,
    value,
    unit,
    device_name,
    device_location,
    sensor_name,
  ) = measurement
  json.object([
    #("timestamp", json.string(birl.to_iso8601(timestamp))),
    #("value", json.float(value)),
    #("unit", json.string(unit)),
    #("device_name", json.string(device_name)),
    #("device_location", json.string(device_location)),
    #("sensor_name", json.string(sensor_name)),
  ])
  |> json.to_string
}

pub fn measurements_from_json(
  json_string: String,
) -> Result(List(Measurement), json.DecodeError) {
  let measurement_decoder = {
    use timestamp_str <- decode.field("timestamp", decode.string)
    use value <- decode.field("value", decode.float)
    use unit <- decode.field("unit", decode.string)
    use device_name <- decode.field("device_name", decode.string)
    use device_location <- decode.field("device_location", decode.string)
    use sensor_name <- decode.field("sensor_name", decode.string)
    let assert Ok(ts) = birl.parse(timestamp_str)
    decode.success(Measurement(
      ts,
      value,
      unit,
      device_name,
      device_location,
      sensor_name,
    ))
  }
  json.parse(json_string, decode.list(measurement_decoder))
}

pub fn get_measurements(
  url: String,
) -> Result(List(Measurement), httpc.HttpError) {
  let assert Ok(base_req) = request.to(url)
  use resp <- result.try(httpc.send(base_req))
  let assert Ok(measurements) = measurements_from_json(resp.body)
  Ok(measurements)
}

pub fn get_mesurements_by_sensor_and_device_id(
  base_url: String,
  device_id: Int,
  sensor_id: Int,
) -> Result(List(Measurement), httpc.HttpError) {
  let assert Ok(base_req) =
    request.to(
      base_url
      <> "/api/devices/"
      <> int.to_string(device_id)
      <> "/sensors/"
      <> int.to_string(sensor_id)
      <> "/measurements",
    )
  use resp <- result.try(httpc.send(base_req))
  let assert Ok(measurements) = measurements_from_json(resp.body)
  Ok(measurements)
}

pub fn get_latest_mesurement_by_sensor_and_device_id(
  base_url: String,
  device_id: Int,
  sensor_id: Int,
) -> Result(Measurement, httpc.HttpError) {
  let assert Ok(base_req) =
    request.to(
      base_url
      <> "/api/devices/"
      <> int.to_string(device_id)
      <> "/sensors/"
      <> int.to_string(sensor_id)
      <> "/measurements/latest",
    )
  use resp <- result.try(httpc.send(base_req))
  let assert Ok(measurements) = measurement_from_json(resp.body)
  Ok(measurements)
}

pub fn get_latest_measurement_with_process(
  base_url: String,
  device_id: Int,
  sensor_id: Int,
) -> process.Subject(Result(Measurement, httpc.HttpError)) {
  let subject = process.new_subject()

  process.spawn(fn() {
    let result =
      get_latest_mesurement_by_sensor_and_device_id(
        base_url,
        device_id,
        sensor_id,
      )
    process.send(subject, result)
  })

  subject
}

pub fn find_measurements_by_device_name(
  measurements: List(Measurement),
  name: String,
) -> List(Measurement) {
  measurements
  |> list.filter(fn(measurement) {
    let Measurement(_, _, _, device_name, _, _) = measurement
    device_name == name
  })
}

pub fn find_measurements_close_in_time(
  measurements: List(Measurement),
  reference_time: birl.Time,
  threshold_seconds: Int,
) -> List(Measurement) {
  measurements
  |> list.filter(fn(measurement) {
    let Measurement(timestamp, _, _, _, _, _) = measurement
    let reference_unix = birl.to_unix(reference_time)
    let timestamp_unix = birl.to_unix(timestamp)
    let difference_seconds = timestamp_unix - reference_unix
    let abs_difference = int.absolute_value(difference_seconds)
    abs_difference <= threshold_seconds
  })
}

pub fn find_measurements_close_to_measurement(
  reference_measurement: Measurement,
  other_measurements: List(Measurement),
  threshold_seconds: Int,
) -> List(Measurement) {
  let Measurement(reference_timestamp, _, _, _, _, _) = reference_measurement
  find_measurements_close_in_time(
    other_measurements,
    reference_timestamp,
    threshold_seconds,
  )
}

pub fn celsius_to_kelvin(celsius: Float) -> Float {
  celsius +. 273.15
}

pub fn average_measurement(
  measurements: List(Measurement),
) -> Result(Float, String) {
  case measurements {
    [] -> Error("Cannot calculate average of empty list")
    _ -> {
      // Find the most recent timestamp as reference
      let reference_time =
        measurements
        |> list.map(fn(m) {
          let Measurement(ts, _, _, _, _, _) = m
          ts
        })
        |> list.sort(fn(a, b) {
          case birl.compare(a, b) {
            order.Gt -> order.Gt
            order.Lt -> order.Lt
            order.Eq -> order.Eq
          }
        })
        |> list.last
        |> result.unwrap(birl.now())

      // Calculate time-weighted average
      let weighted_sum =
        measurements
        |> list.fold(0.0, fn(acc, measurement) {
          let Measurement(timestamp, value, _, _, _, _) = measurement
          let time_diff_seconds =
            birl.to_unix(reference_time) - birl.to_unix(timestamp)
          // Weight decreases with time difference (more recent = higher weight)
          // Using exponential decay: weight = e^(-time_diff / 3600) for hourly decay
          let assert Ok(weight) =
            float.power(
              2.718281828,
              -1.0 *. int.to_float(time_diff_seconds) /. 3600.0,
            )
          acc +. value *. weight
        })

      let total_weight =
        measurements
        |> list.fold(0.0, fn(acc, measurement) {
          let Measurement(timestamp, _, _, _, _, _) = measurement
          let time_diff_seconds =
            birl.to_unix(reference_time) - birl.to_unix(timestamp)
          let assert Ok(weight) =
            float.power(
              2.718281828,
              -1.0 *. int.to_float(time_diff_seconds) /. 3600.0,
            )
          acc +. weight
        })

      Ok(weighted_sum /. total_weight)
    }
  }
}

pub fn print_all_ratios(device_id: Int, sensor_id: Int) {
  let assert Ok(measurements_inside) =
    get_mesurements_by_sensor_and_device_id(
      "http://hemrs.frikk.io",
      device_id,
      sensor_id,
    )

  let assert Ok(measurements_outside) =
    get_mesurements_by_sensor_and_device_id(
      "http://hemrs.frikk.io",
      device_id,
      sensor_id,
    )

  measurements_inside
  |> list.each(fn(m) {
    let assert Ok(approx_outside) =
      find_measurements_close_to_measurement(m, measurements_outside, 6000)
      |> average_measurement

    let i = celsius_to_kelvin(m.value)
    let o = celsius_to_kelvin(approx_outside)

    let r = o /. i
    io.println(
      "K Ratio: "
      <> float.to_string(r)
      <> " (Outside/Inside)"
      <> " Timestamp "
      <> birl.to_iso8601(m.timestamp),
    )
  })

  io.println("len: " <> list.length(measurements_inside) |> int.to_string)
}
