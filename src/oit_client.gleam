import device.{get_devices}
import gleam/erlang/process
import gleam/io
import measurement
import sensor.{get_sensors}

pub fn main() {
  let devices_subject = process.new_subject()
  let sensors_subject = process.new_subject()

  process.spawn(fn() {
    let result = get_devices("http://hemrs.frikk.io/api/devices")
    process.send(devices_subject, result)
  })

  process.spawn(fn() {
    let result = get_sensors("http://hemrs.frikk.io/api/sensors")
    process.send(sensors_subject, result)
  })

  let assert Ok(devices_result) = process.receive(devices_subject, within: 5000)
  let assert Ok(sensors_result) = process.receive(sensors_subject, within: 5000)
  let assert Ok(devices) = devices_result
  let assert Ok(sensors) = sensors_result

  let assert Ok(device_inside) =
    device.find_devices_by_name(devices, "esp32_stue")
  let assert Ok(sensor_inside) =
    sensor.find_sensor_by_name(sensors, "DHT11 Temperature")
  let assert Ok(device_outside) =
    device.find_devices_by_name(devices, "wictk_met")
  let assert Ok(sensor_outside) =
    sensor.find_sensor_by_name(sensors, "temperature")

  let assert Ok(measurements_inside) =
    measurement.get_mesurements_by_sensor_and_device_id(
      "http://hemrs.frikk.io",
      device_inside.id,
      sensor_inside.id,
    )

  let assert Ok(measurements_outside) =
    measurement.get_mesurements_by_sensor_and_device_id(
      "http://hemrs.frikk.io",
      device_outside.id,
      sensor_outside.id,
    )

  io.println(measurement.measurements_to_string(measurements_inside))
  io.println(measurement.measurements_to_string(measurements_outside))
}
