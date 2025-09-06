import device.{devices_to_string, get_devices}
import gleam/erlang/process
import gleam/io
import gleam/string
import measurement.{get_measurements, measurements_to_string}
import sensor.{get_sensors, sensors_to_string}

pub fn main() {
  let devices_subject = process.new_subject()
  let sensors_subject = process.new_subject()
  let measurements_subject = process.new_subject()

  process.spawn(fn() {
    let result = get_devices("http://hemrs.frikk.io/api/devices")
    process.send(devices_subject, result)
  })

  process.spawn(fn() {
    let result = get_sensors("http://hemrs.frikk.io/api/sensors")
    process.send(sensors_subject, result)
  })

  process.spawn(fn() {
    let result = get_measurements("http://hemrs.frikk.io/api/measurements")
    process.send(measurements_subject, result)
  })

  let devices_result = process.receive(devices_subject, within: 5000)
  let sensors_result = process.receive(sensors_subject, within: 5000)
  let measurements_result = process.receive(measurements_subject, within: 50000)

  case devices_result {
    Ok(Ok(devices)) -> io.println("Devices:\n" <> devices_to_string(devices))
    Ok(Error(e)) -> io.println("Failed to fetch devices: " <> string.inspect(e))
    Error(_) -> io.println("Timeout waiting for devices")
  }

  case sensors_result {
    Ok(Ok(sensors)) -> io.println("Sensors:\n" <> sensors_to_string(sensors))
    Ok(Error(e)) -> io.println("Failed to fetch sensors: " <> string.inspect(e))
    Error(_) -> io.println("Timeout waiting for sensors")
  }

  case measurements_result {
    Ok(Ok(measurements)) ->
      io.println("Measurements:\n" <> measurements_to_string(measurements))
    Ok(Error(e)) ->
      io.println("Failed to fetch measurements: " <> string.inspect(e))
    Error(_) -> io.println("Timeout waiting for measurements")
  }
}
