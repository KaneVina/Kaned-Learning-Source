import axiosClient from "../api/axiosClient";

export const signup = (payload) => {
  return axiosClient.post("/users/signup", payload);
};

export const signin = (payload) => {
  return axiosClient.post("/users/signin", payload);
};
