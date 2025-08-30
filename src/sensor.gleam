import gleam/dynamic/decode
import gleam/json
import gleam/http/request
import gleam/httpc
import gleam/result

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
    #( "id", json.int(id)),
    #( "name", json.string(name)),
    #( "unit", json.string(unit)),
  ])
  |> json.to_string
}

// Fetch a Sensor from a URL, parse JSON, return Result(Sensor, httpc.HttpError)
pub fn get_sensor(url: String) -> Result(Sensor, httpc.HttpError) {
  let assert Ok(base_req) = request.to(url)

  use resp <- result.try(httpc.send(base_req))

  let assert Ok(sensor) = sensor_from_json(resp.body)
  Ok(sensor)
}
