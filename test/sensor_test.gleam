import gleeunit/should
import sensor.{
  Sensor, find_sensor_by_name, sensor_from_json, sensor_to_json,
  sensor_to_string, sensors_from_json, sensors_to_string,
}

pub fn sensor_to_string_test() {
  let sensor = Sensor(1, "Temperature", "Celsius")
  sensor_to_string(sensor)
  |> should.equal("Sensor { id: 1, name: Temperature, unit: Celsius }")
}

pub fn sensors_to_string_test() {
  let sensors = [
    Sensor(1, "Temperature", "Celsius"),
    Sensor(2, "Humidity", "Percent"),
  ]
  sensors_to_string(sensors)
  |> should.equal(
    "Sensor { id: 1, name: Temperature, unit: Celsius }\nSensor { id: 2, name: Humidity, unit: Percent }",
  )
}

pub fn sensor_from_json_test() {
  let json = "{\"id\": 1, \"name\": \"Temperature\", \"unit\": \"Celsius\"}"
  let assert Ok(sensor) = sensor_from_json(json)
  sensor |> should.equal(Sensor(1, "Temperature", "Celsius"))
}

pub fn sensor_from_json_invalid_test() {
  let json = "{\"id\": \"invalid\", \"name\": \"Test\", \"unit\": \"Test\"}"
  sensor_from_json(json) |> should.be_error()
}

pub fn sensor_to_json_test() {
  let sensor = Sensor(1, "Temperature", "Celsius")
  sensor_to_json(sensor)
  |> should.equal("{\"id\":1,\"name\":\"Temperature\",\"unit\":\"Celsius\"}")
}

pub fn sensors_from_json_test() {
  let json =
    "[{\"id\": 1, \"name\": \"Temperature\", \"unit\": \"Celsius\"}, {\"id\": 2, \"name\": \"Humidity\", \"unit\": \"Percent\"}]"
  let assert Ok(sensors) = sensors_from_json(json)
  sensors
  |> should.equal([
    Sensor(1, "Temperature", "Celsius"),
    Sensor(2, "Humidity", "Percent"),
  ])
}

pub fn sensors_from_json_invalid_test() {
  let json = "[{\"id\": \"invalid\", \"name\": \"Test\", \"unit\": \"Test\"}]"
  sensors_from_json(json) |> should.be_error()
}

pub fn find_sensor_by_name_success_test() {
  let sensors = [
    Sensor(1, "Temperature", "Celsius"),
    Sensor(2, "Humidity", "Percent"),
    Sensor(3, "Pressure", "hPa"),
  ]
  let assert Ok(sensor) = find_sensor_by_name(sensors, "Humidity")
  sensor |> should.equal(Sensor(2, "Humidity", "Percent"))
}

pub fn find_sensor_by_name_not_found_test() {
  let sensors = [
    Sensor(1, "Temperature", "Celsius"),
    Sensor(2, "Humidity", "Percent"),
  ]
  find_sensor_by_name(sensors, "Non-existent Sensor")
  |> should.equal(Error("Sensor with name Non-existent Sensor not found"))
}
