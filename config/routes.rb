# frozen_string_literal: true

DiscourseRfd::Engine.routes.draw do
  get "/" => "rfds#index"
  get "/list" => "rfds#list"
  put "/:topic_id/state" => "rfds#update_state"
  post "/:topic_id/cosponsor" => "rfds#add_cosponsor"
  delete "/:topic_id/cosponsor" => "rfds#remove_cosponsor"
  put "/:topic_id/supersede" => "rfds#supersede"
end

Discourse::Application.routes.draw { mount ::DiscourseRfd::Engine, at: "rfd" }
