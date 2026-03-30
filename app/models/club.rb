class Club < ApplicationRecord
  has_one_attached :logo

  has_many :home_matches, class_name: "Match", foreign_key: "home_team_id"
  has_many :away_matches, class_name: "Match", foreign_key: "away_team_id"
  has_many :players
  belongs_to :league

  # PROBLEM 1: Logic moved from Controller to Model
  # We use Ruby's map and sum because 'age' is a method, not a DB column
  def average_player_age
    return 0 if players.empty?
    ages = players.map(&:age)
    (ages.sum.to_f / ages.size).round(1)
  end

  def matches
    Match.where("home_team_id = ? OR away_team_id = ?", self.id, self.id)
  end

  def matches_on(year = nil)
    return nil unless year
    matches.where(kicked_off_at: Date.new(year, 1, 1).in_time_zone.all_year)
  end

  def won?(match)
    match.winner == self
  end

  def lost?(match)
    match.loser == self
  end

  def draw?(match)
    match.draw?
  end

  # PROBLEM 3: Refactored to eliminate code duplication using a private helper
  def win_on(year)
    count_matches_by_result(year, :won?)
  end

  def lost_on(year)
    count_matches_by_result(year, :lost?)
  end

  def draw_on(year)
    count_matches_by_result(year, :draw?)
  end

  private

  # Helper method to DRY up the code
  def count_matches_by_result(year_int, result_method)
    year_date = Date.new(year_int, 1, 1)
    matches.where(kicked_off_at: year_date.all_year).count do |match|
      send(result_method, match)
    end
  end
end