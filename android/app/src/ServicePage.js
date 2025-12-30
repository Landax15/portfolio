import React, { useState, useEffect } from "react";
import axios from "axios";
import { motion } from "framer-motion";
import { AlertTriangle, CheckCircle, XCircle, Cloud, Loader2 } from "lucide-react";

const API_KEY = "YOUR_API_KEY"; // 🔑 حط المفتاح متاعك من aviationstack.com
const WEATHER_KEY = "YOUR_WEATHER_API_KEY"; // حط مفتاح ta3 openweathermap.org

const ServicePage = () => {
  const [flightNumber, setFlightNumber] = useState("");
  const [flightData, setFlightData] = useState(null);
  const [weatherData, setWeatherData] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  const fetchFlightData = async () => {
    if (!flightNumber) return;
    setLoading(true);
    setError("");
    try {
      const response = await axios.get(
        `https://api.aviationstack.com/v1/flights?access_key=${API_KEY}&flight_iata=${flightNumber}`
      );
      const flight = response.data.data[0];
      setFlightData(flight);

      if (flight?.departure?.airport) {
        fetchWeatherData(flight.departure.airport);
      }
    } catch (err) {
      setError("❌ Erreur lors du chargement des données du vol.");
    } finally {
      setLoading(false);
    }
  };

  const fetchWeatherData = async (airport) => {
    try {
      const weatherRes = await axios.get(
        `https://api.openweathermap.org/data/2.5/weather?q=${airport}&appid=${WEATHER_KEY}&units=metric`
      );
      setWeatherData(weatherRes.data);
    } catch (err) {
      console.log("Weather API Error:", err);
    }
  };

  useEffect(() => {
    if (flightNumber) {
      const interval = setInterval(fetchFlightData, 60000);
      return () => clearInterval(interval);
    }
  }, [flightNumber]);

  const getStatusAlert = (status) => {
    switch (status?.toLowerCase()) {
      case "active":
        return { color: "bg-green-100 text-green-700", icon: <CheckCircle /> };
      case "cancelled":
        return { color: "bg-red-100 text-red-700", icon: <XCircle /> };
      case "delayed":
        return { color: "bg-yellow-100 text-yellow-700", icon: <AlertTriangle /> };
      default:
        return { color: "bg-gray-100 text-gray-700", icon: <Loader2 className="animate-spin" /> };
    }
  };

  const status = getStatusAlert(flightData?.flight_status);

  return (
    <div className="min-h-screen bg-gradient-to-b from-blue-50 to-blue-200 p-8 flex flex-col items-center">
      <h1 className="text-4xl font-bold mb-6 text-blue-800">✈️ AirLink Services</h1>

      <div className="bg-white shadow-xl rounded-2xl p-6 w-full max-w-md">
        <div className="flex mb-4">
          <input
            type="text"
            placeholder="Enter Flight Number (e.g. TU716)"
            className="flex-1 border border-gray-300 rounded-l-xl p-3 focus:outline-none"
            value={flightNumber}
            onChange={(e) => setFlightNumber(e.target.value)}
          />
          <button
            onClick={fetchFlightData}
            className="bg-blue-600 hover:bg-blue-700 text-white rounded-r-xl px-5"
          >
            Search
          </button>
        </div>

        {loading && (
          <div className="flex justify-center py-6">
            <Loader2 className="animate-spin text-blue-600" size={32} />
          </div>
        )}

        {error && <p className="text-red-500 text-center">{error}</p>}

        {flightData && (
          <motion.div
            className={`mt-6 p-4 rounded-xl shadow-inner ${status.color}`}
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.5 }}
          >
            <div className="flex items-center gap-3">
              {status.icon}
              <h2 className="text-xl font-semibold">
                {flightData.airline?.name} ({flightData.flight?.iata})
              </h2>
            </div>

            <p className="mt-2">
              <strong>From:</strong> {flightData.departure?.airport} (
              {flightData.departure?.iata})
            </p>
            <p>
              <strong>To:</strong> {flightData.arrival?.airport} (
              {flightData.arrival?.iata})
            </p>
            <p className="mt-2">
              <strong>Status:</strong>{" "}
              <span className="uppercase">{flightData.flight_status}</span>
            </p>
          </motion.div>
        )}

        {weatherData && (
          <motion.div
            className="mt-6 bg-blue-100 rounded-xl p-4 flex items-center gap-3"
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            transition={{ delay: 0.5 }}
          >
            <Cloud className="text-blue-600" />
            <div>
              <p className="font-semibold">{weatherData.name}</p>
              <p>{weatherData.weather[0].description}</p>
              <p className="text-sm">🌡️ {weatherData.main.temp}°C</p>
            </div>
          </motion.div>
        )}
      </div>
    </div>
  );
};

export default ServicePage;
