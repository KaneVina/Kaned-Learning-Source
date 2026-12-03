import axiosClient from "../api/axiosClient";

export const getReports = () => {
  return axiosClient.get("/reports");
};
