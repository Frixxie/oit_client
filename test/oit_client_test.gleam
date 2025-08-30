import birl
import device
import gleam/dynamic/decode
import gleam/json
import gleam/list
import gleeunit
import measurement
import sensor

pub fn main() -> Nil {
  gleeunit.main()
}

// gleeunit test functions end in `_test`
pub fn hello_world_test() {
  let name = "Joe"
  let greeting = "Hello, " <> name <> "!"

  assert greeting == "Hello, Joe!"
}

pub fn devices_from_json_test() {
  let json_str =
    "[{\"id\":1,\"name\":\"dev1\",\"location\":\"lab\"},{\"id\":2,\"name\":\"dev2\",\"location\":\"office\"}]"
  let expected = [
    device.Device(1, "dev1", "lab"),
    device.Device(2, "dev2", "office"),
  ]
  let result = device.devices_from_json(json_str)
  assert result == Ok(expected)
}

pub fn get_devices_test() {
  let result = device.get_devices("http://localhost:9999/should_fail")
  // Should be an Error, since no server is running
  case result {
    Error(_) -> {
      assert True
      Nil
    }
    Ok(_) -> {
      assert False
      Nil
    }
  }
}

pub fn find_devices_by_name_test() {
  let devices = [
    device.Device(1, "dev1", "lab"),
    device.Device(2, "dev2", "office"),
    device.Device(3, "dev1", "office"),
  ]
  let filtered = device.find_devices_by_name(devices, "dev1")
  let expected = [
    device.Device(1, "dev1", "lab"),
    device.Device(3, "dev1", "office"),
  ]
  assert filtered == expected
}

pub fn measurement_to_json_test() {
  let timestamp = birl.now()
  let m = measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp")
  let json_str = measurement.measurement_to_json(m)
  let expected =
    json.object([
      #("timestamp", json.string(birl.to_iso8601(timestamp))),
      #("value", json.float(42.0)),
      #("unit", json.string("C")),
      #("device_name", json.string("dev1")),
      #("device_location", json.string("lab")),
      #("sensor_name", json.string("temp")),
    ])
    |> json.to_string
  let parsed_actual = json.parse(json_str, decode.dynamic)
  let parsed_expected = json.parse(expected, decode.dynamic)
  assert parsed_actual == parsed_expected
}

pub fn measurement_from_json_test() {
  let timestamp = birl.now()
  let timestamp_str = birl.to_iso8601(timestamp)
  let json_str =
    json.object([
      #("timestamp", json.string(timestamp_str)),
      #("value", json.float(42.0)),
      #("unit", json.string("C")),
      #("device_name", json.string("dev1")),
      #("device_location", json.string("lab")),
      #("sensor_name", json.string("temp")),
    ])
    |> json.to_string
  let expected =
    measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp")
  let result = measurement.measurement_from_json(json_str)
  // Allow for small time differences due to birl.now()
  case result {
    Ok(measurement.Measurement(ts, v, u, dn, dl, sn)) -> {
      assert v == 42.0
      assert u == "C"
      assert dn == "dev1"
      assert dl == "lab"
      assert sn == "temp"
      // Check timestamp is close (within 1 second)
      assert birl.to_iso8601(ts) == timestamp_str
    }
    _ -> {
      assert False
    }
  }
}

pub fn sensor_to_json_test() {
  let s = sensor.Sensor(1, "Temperature", "Celsius")
  let json_str = sensor.sensor_to_json(s)
  let expected = "{\"id\":1,\"name\":\"Temperature\",\"unit\":\"Celsius\"}"
  // Parse both to objects for comparison (order-insensitive)
  let parsed_actual = json.parse(json_str, decode.dynamic)
  let parsed_expected = json.parse(expected, decode.dynamic)
  assert parsed_actual == parsed_expected
}

pub fn sensor_from_json_test() {
  let json_str = "{\"id\":2,\"name\":\"Humidity\",\"unit\":\"%\"}"
  let expected = sensor.Sensor(2, "Humidity", "%")
  let result = sensor.sensor_from_json(json_str)
  assert result == Ok(expected)
}

pub fn sensors_from_json_test() {
  let json_str =
    "[{\"id\":1,\"name\":\"Temperature\",\"unit\":\"C\"},{\"id\":2,\"name\":\"Humidity\",\"unit\":\"%\"}]"
  let expected = [
    sensor.Sensor(1, "Temperature", "C"),
    sensor.Sensor(2, "Humidity", "%"),
  ]
  let result = sensor.sensors_from_json(json_str)
  assert result == Ok(expected)
}

pub fn get_sensors_test() {
  let result = sensor.get_sensors("http://localhost:9999/should_fail")
  // Should be an Error, since no server is running
  case result {
    Error(_) -> {
      assert True
      Nil
    }
    Ok(_) -> {
      assert False
      Nil
    }
  }
}

pub fn find_sensors_by_name_test() {
  let sensors = [
    sensor.Sensor(1, "Temperature", "C"),
    sensor.Sensor(2, "Humidity", "%"),
    sensor.Sensor(3, "Temperature", "F"),
  ]
  let filtered = sensor.find_sensors_by_name(sensors, "Temperature")
  let expected = [
    sensor.Sensor(1, "Temperature", "C"),
    sensor.Sensor(3, "Temperature", "F"),
  ]
  assert filtered == expected
}

pub fn measurements_from_json_test() {
  let timestamp = birl.now()
  let timestamp_str = birl.to_iso8601(timestamp)
  let json_str =
    "["
    <> json.object([
      #("timestamp", json.string(timestamp_str)),
      #("value", json.float(42.0)),
      #("unit", json.string("C")),
      #("device_name", json.string("dev1")),
      #("device_location", json.string("lab")),
      #("sensor_name", json.string("temp")),
    ])
    |> json.to_string
    <> ","
    <> json.object([
      #("timestamp", json.string(timestamp_str)),
      #("value", json.float(43.0)),
      #("unit", json.string("C")),
      #("device_name", json.string("dev2")),
      #("device_location", json.string("lab")),
      #("sensor_name", json.string("temp")),
    ])
    |> json.to_string
    <> "]"
  let expected = [
    measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp"),
    measurement.Measurement(timestamp, 43.0, "C", "dev2", "lab", "temp"),
  ]
  let result = measurement.measurements_from_json(json_str)
  case result {
    Ok([m1, m2]) -> {
      // Compare all fields except timestamp
      assert m1.value == 42.0
      assert m1.unit == "C"
      assert m1.device_name == "dev1"
      assert m1.device_location == "lab"
      assert m1.sensor_name == "temp"
      assert m2.value == 43.0
      assert m2.unit == "C"
      assert m2.device_name == "dev2"
      assert m2.device_location == "lab"
      assert m2.sensor_name == "temp"
    }
    _ -> {
      assert False
      Nil
    }
  }
}

pub fn get_measurements_test() {
  let result = measurement.get_measurements("http://localhost:9999/should_fail")
  // Should be an Error, since no server is running
  case result {
    Error(_) -> {
      assert True
      Nil
    }
    Ok(_) -> {
      assert False
      Nil
    }
  }
}

pub fn find_measurements_by_device_name_test() {
  let timestamp = birl.now()
  let ms = [
    measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp"),
    measurement.Measurement(timestamp, 43.0, "C", "dev2", "lab", "temp"),
    measurement.Measurement(timestamp, 44.0, "C", "dev1", "lab", "temp"),
  ]
  let filtered = measurement.find_measurements_by_device_name(ms, "dev1")
  let expected = [
    measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp"),
    measurement.Measurement(timestamp, 44.0, "C", "dev1", "lab", "temp"),
  ]
  assert filtered == expected
}
