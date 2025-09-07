import gleam/dynamic/decode
import gleam/erlang/process
import gleam/http/request
import gleam/httpc
import gleam/int
import gleam/json
import gleam/list
import gleam/result
import gleam/string

pub fn device_to_string(device: Device) -> String {
  let Device(id, name, location) = device
  string.concat([
    "Device { id: ",
    int.to_string(id),
    ", name: ",
    name,
    ", location: ",
    location,
    " }",
  ])
}

pub fn devices_to_string(devices: List(Device)) -> String {
  devices
  |> list.map(device_to_string)
  |> string.join("\n")
}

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

pub fn devices_from_json(
  json_string: String,
) -> Result(List(Device), json.DecodeError) {
  let device_decoder = {
    use id <- decode.field("id", decode.int)
    use name <- decode.field("name", decode.string)
    use location <- decode.field("location", decode.string)
    decode.success(Device(id, name, location))
  }
  json.parse(json_string, decode.list(device_decoder))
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

pub fn get_devices(url: String) -> Result(List(Device), httpc.HttpError) {
  let assert Ok(base_req) = request.to(url)
  use resp <- result.try(httpc.send(base_req))
  let assert Ok(devices) = devices_from_json(resp.body)
  Ok(devices)
}

pub fn get_devices_with_process(
  url: String,
) -> process.Subject(Result(List(Device), httpc.HttpError)) {
  let subject = process.new_subject()

  process.spawn(fn() {
    let result = get_devices(url)
    process.send(subject, result)
  })

  subject
}

pub fn find_devices_by_name(
  devices: List(Device),
  name: String,
) -> Result(Device, String) {
  devices
  |> list.find(fn(d) {
    let Device(_, device_name, _) = d
    device_name == name
  })
  |> result.map_error(fn(_a) { "Device with name " <> name <> " not found" })
}
