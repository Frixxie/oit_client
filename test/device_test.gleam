import device.{
  Device, device_from_json, device_to_json, device_to_string, devices_from_json,
  devices_to_string, find_devices_by_name,
}
import gleeunit/should

pub fn device_to_string_test() {
  let device = Device(1, "Temperature Sensor", "Room A")
  device_to_string(device)
  |> should.equal(
    "Device { id: 1, name: Temperature Sensor, location: Room A }",
  )
}

pub fn devices_to_string_test() {
  let devices = [
    Device(1, "Temp Sensor", "Room A"),
    Device(2, "Humidity Sensor", "Room B"),
  ]
  devices_to_string(devices)
  |> should.equal(
    "Device { id: 1, name: Temp Sensor, location: Room A }\nDevice { id: 2, name: Humidity Sensor, location: Room B }",
  )
}

pub fn device_from_json_test() {
  let json =
    "{\"id\": 1, \"name\": \"Temperature Sensor\", \"location\": \"Room A\"}"
  let assert Ok(device) = device_from_json(json)
  device |> should.equal(Device(1, "Temperature Sensor", "Room A"))
}

pub fn device_from_json_invalid_test() {
  let json = "{\"id\": \"invalid\", \"name\": \"Test\", \"location\": \"Test\"}"
  device_from_json(json) |> should.be_error()
}

pub fn device_to_json_test() {
  let device = Device(1, "Temperature Sensor", "Room A")
  device_to_json(device)
  |> should.equal(
    "{\"id\":1,\"name\":\"Temperature Sensor\",\"location\":\"Room A\"}",
  )
}

pub fn devices_from_json_test() {
  let json =
    "[{\"id\": 1, \"name\": \"Temp Sensor\", \"location\": \"Room A\"}, {\"id\": 2, \"name\": \"Humidity Sensor\", \"location\": \"Room B\"}]"
  let assert Ok(devices) = devices_from_json(json)
  devices
  |> should.equal([
    Device(1, "Temp Sensor", "Room A"),
    Device(2, "Humidity Sensor", "Room B"),
  ])
}

pub fn devices_from_json_invalid_test() {
  let json =
    "[{\"id\": \"invalid\", \"name\": \"Test\", \"location\": \"Test\"}]"
  devices_from_json(json) |> should.be_error()
}

pub fn find_devices_by_name_success_test() {
  let devices = [
    Device(1, "Temp Sensor", "Room A"),
    Device(2, "Humidity Sensor", "Room B"),
    Device(3, "Pressure Sensor", "Room C"),
  ]
  let assert Ok(device) = find_devices_by_name(devices, "Humidity Sensor")
  device |> should.equal(Device(2, "Humidity Sensor", "Room B"))
}

pub fn find_devices_by_name_not_found_test() {
  let devices = [
    Device(1, "Temp Sensor", "Room A"),
    Device(2, "Humidity Sensor", "Room B"),
  ]
  find_devices_by_name(devices, "Non-existent Sensor")
  |> should.equal(Error("Device with name Non-existent Sensor not found"))
}
