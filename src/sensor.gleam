import gleam/dynamic/decode
import gleam/erlang/process
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/json
import gleam/list
import gleam/result
import gleam/string

pub fn sensor_to_string(sensor: Sensor) -> String {
  let Sensor(id, name, unit) = sensor
  string.concat([
    "Sensor { id: ",
    int.to_string(id),
    ", name: ",
    name,
    ", unit: ",
    unit,
    " }",
  ])
}

pub fn sensors_to_string(sensors: List(Sensor)) -> String {
  sensors
  |> list.map(sensor_to_string)
  |> string.join("\n")
}

pub type Sensor {
  Sensor(id: Int, name: String, unit: String)
}

pub fn sensor_from_json(json_string: String) -> Result(Sensor, json.DecodeError) {
  let sensor_decoder = {
    use id <- decode.field("id", decode.int)
    use name <- decode.field("name", decode.string)
    use unit <- decode.field("unit", decode.string)
    decode.success(Sensor(id, name, unit))
  }
  json.parse(json_string, sensor_decoder)
}

pub fn sensor_to_json(sensor: Sensor) -> String {
  let Sensor(id, name, unit) = sensor
  json.object([
    #("id", json.int(id)),
    #("name", json.string(name)),
    #("unit", json.string(unit)),
  ])
  |> json.to_string
}

pub fn sensors_from_json(
  json_string: String,
) -> Result(List(Sensor), json.DecodeError) {
  let sensor_decoder = {
    use id <- decode.field("id", decode.int)
    use name <- decode.field("name", decode.string)
    use unit <- decode.field("unit", decode.string)
    decode.success(Sensor(id, name, unit))
  }
  json.parse(json_string, decode.list(sensor_decoder))
}

pub fn get_sensors(url: String) -> Result(List(Sensor), httpc.HttpError) {
  let assert Ok(base_req) = request.to(url)
  use resp <- result.try(httpc.send(base_req))
  let assert Ok(sensors) = sensors_from_json(resp.body)
  Ok(sensors)
}

pub fn get_sensors_with_process(
  url: String,
) -> process.Subject(Result(List(Sensor), httpc.HttpError)) {
  let subject = process.new_subject()

  process.spawn(fn() {
    let result = get_sensors(url)
    process.send(subject, result)
  })

  subject
}

pub fn find_sensor_by_name(
  sensors: List(Sensor),
  name: String,
) -> Result(Sensor, String) {
  sensors
  |> list.find(fn(s) {
    let Sensor(_, sensor_name, _) = s
    sensor_name == name
  })
  |> result.map_error(fn(_a) { "Sensor with name " <> name <> " not found" })
}
