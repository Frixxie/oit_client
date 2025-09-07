import birl
import gleam/dynamic/decode
import gleam/float
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/json
import gleam/list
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

pub fn kelvin_ratio(
  measurement1: Measurement,
  measurement2: Measurement,
) -> Result(Float, String) {
  let Measurement(_, value1, _, _, _, _) = measurement1
  let Measurement(_, value2, _, _, _, _) = measurement2

  let kelvin1 = celsius_to_kelvin(value1)
  let kelvin2 = celsius_to_kelvin(value2)

  case kelvin2 {
    0.0 -> Error("Cannot divide by zero Kelvin")
    _ -> Ok(kelvin1 /. kelvin2)
  }
}

pub fn average_measurement(
  measurements: List(Measurement),
) -> Result(Float, String) {
  case measurements {
    [] -> Error("Cannot calculate average of empty list")
    _ -> {
      let sum = measurements |> list.fold(0.0, fn(acc, measurement) {
        let Measurement(_, value, _, _, _, _) = measurement
        acc +. value
      })
      let count = list.length(measurements) |> int.to_float
      Ok(sum /. count)
    }
  }
}
