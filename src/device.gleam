import gleam/dynamic/decode
import gleam/http/request
import gleam/httpc
import gleam/json
import gleam/result

pub type Device {
  Device(id: Int, name: String, location: String)
}

pub fn device_from_json(json_string: String) -> Result(Device, json.DecodeError) {
  let device_decoder = {
    use id <- decode.field("id", decode.int)
    use name <- decode.field("name", decode.string)
    use location <- decode.field("location", decode.string)
    decode.success(Device(id, name, location))
  }
  json.parse(json_string, device_decoder)
}

pub fn device_to_json(device: Device) -> String {
  let Device(id, name, location) = device
  json.object([
    #("id", json.int(id)),
    #("name", json.string(name)),
    #("location", json.string(location)),
  ])
  |> json.to_string
}

pub fn get_device(url: String) -> Result(Device, httpc.HttpError) {
  let assert Ok(base_req) = request.to(url)

  use resp <- result.try(httpc.send(base_req))

  let assert Ok(device) = device_from_json(resp.body)
  Ok(device)
}
