import gleam/dynamic/decode
import gleam/json
import gleeunit
import measurement
import birl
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

pub fn measurement_to_json_test() {
  let timestamp = birl.now()
  let m = measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp")
  let json_str = measurement.measurement_to_json(m)
  let expected = json.object([
    #( "timestamp", json.string(birl.to_iso8601(timestamp)) ),
    #( "value", json.float(42.0) ),
    #( "unit", json.string("C") ),
    #( "device_name", json.string("dev1") ),
    #( "device_location", json.string("lab") ),
    #( "sensor_name", json.string("temp") )
  ]) |> json.to_string
  let parsed_actual = json.parse(json_str, decode.dynamic)
  let parsed_expected = json.parse(expected, decode.dynamic)
  assert parsed_actual == parsed_expected
}

pub fn measurement_from_json_test() {
  let timestamp = birl.now()
  let timestamp_str = birl.to_iso8601(timestamp)
  let json_str = json.object([
    #( "timestamp", json.string(timestamp_str) ),
    #( "value", json.float(42.0) ),
    #( "unit", json.string("C") ),
    #( "device_name", json.string("dev1") ),
    #( "device_location", json.string("lab") ),
    #( "sensor_name", json.string("temp") )
  ]) |> json.to_string
  let expected = measurement.Measurement(timestamp, 42.0, "C", "dev1", "lab", "temp")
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

pub fn get_sensor_test() {
  let result = sensor.get_sensor("http://localhost:9999/should_fail")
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

pub fn get_measurement_test() {
  let result = measurement.get_measurement("http://localhost:9999/should_fail")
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
