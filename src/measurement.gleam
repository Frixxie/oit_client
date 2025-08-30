import birl
import gleam/dynamic/decode
import gleam/float
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/io
import gleam/json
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
  io.println("Fetching measurements from " <> url)
  use resp <- result.try(httpc.send(base_req))
  io.println("Response status: " <> int.to_string(resp.status))
  let assert Ok(measurements) = measurements_from_json(resp.body)
  Ok(measurements)
}

import gleam/list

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
