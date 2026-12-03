import axiosClient from "../api/axiosClient";

export const getUsers = () => {
  return axiosClient.get("/users");
};
