import birl
import device
import gleam/erlang/process
import gleam/float

import gleam/io
import measurement
import sensor

pub fn main() {
  let devices_subject =
    device.get_devices_with_process("http://hemrs.frikk.io/api/devices")

  let sensors_subject =
    sensor.get_sensors_with_process("http://hemrs.frikk.io/api/sensors")

  let assert Ok(devices_result) = process.receive(devices_subject, within: 5000)
  let assert Ok(devices) = devices_result

  let assert Ok(sensors_result) = process.receive(sensors_subject, within: 5000)
  let assert Ok(sensors) = sensors_result

  let assert Ok(device_inside) =
    device.find_devices_by_name(devices, "esp32_stue")
  let assert Ok(sensor_inside) =
    sensor.find_sensor_by_name(sensors, "DHT11 Temperature")
  let assert Ok(device_outside) =
    device.find_devices_by_name(devices, "wictk_met")
  let assert Ok(sensor_outside) =
    sensor.find_sensor_by_name(sensors, "temperature")

  let latest_inside_subject =
    measurement.get_latest_measurement_with_process(
      "http://hemrs.frikk.io",
      device_inside.id,
      sensor_inside.id,
    )

  let latest_outside_subject =
    measurement.get_latest_measurement_with_process(
      "http://hemrs.frikk.io",
      device_outside.id,
      sensor_outside.id,
    )

  let assert Ok(latest_inside_result) =
    process.receive(latest_inside_subject, within: 5000)
  let assert Ok(latest_inside) = latest_inside_result

  let assert Ok(latest_outside_result) =
    process.receive(latest_outside_subject, within: 5000)
  let assert Ok(latest_outside) = latest_outside_result

  let i = measurement.celsius_to_kelvin(latest_inside.value)
  let o = measurement.celsius_to_kelvin(latest_outside.value)
  let r = i /. o

  io.println(
    "Temperature inside: "
    <> float.to_string(latest_inside.value)
    <> " °C Timestamp "
    <> birl.to_iso8601(latest_inside.timestamp),
  )
  io.println(
    "Temperature outside: "
    <> float.to_string(latest_outside.value)
    <> " °C Timestamp "
    <> birl.to_iso8601(latest_outside.timestamp),
  )
  io.println(
    "Latest K Ratio: "
    <> float.to_string(r)
    <> " (Inside/Outside)"
    <> " Timestamp "
    <> birl.to_iso8601(latest_inside.timestamp),
  )
}
