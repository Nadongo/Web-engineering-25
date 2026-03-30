class League < ApplicationRecord
  has_many :clubs
  
  WIN_POINTS = 3
  DRAW_POINTS = 1

  def table_rows(year = Time.current.year)
  # 1. Create the row objects
  rows = clubs.map do |club|
    Poros::LeagueTableRow.new(club, year)
  end

  # 2. Sort the rows (Points > Goal Diff > Wins > Name)
  sorted_rows = rows.sort do |a, b|
    [b.points, b.goal_difference, b.win, a.club.name] <=> [a.points, a.goal_difference, a.win, b.club.name]
  end

  # 3. Assign the rank (Logic for shared rankings)
  current_rank = 1
  sorted_rows.each_with_index do |row, index|
    if index > 0
      prev_row = sorted_rows[index - 1]
      # If all tie-breaker stats are NOT the same, increase the rank
      if row.points != prev_row.points || row.goal_difference != prev_row.goal_difference || row.win != prev_row.win
        current_rank = index + 1
      end
    end
    row.rank = current_rank
  end

  sorted_rows
end
end