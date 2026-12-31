# スキルに実務経験・個人開発経験の区分を追加する
class AddExperienceToSkills < ActiveRecord::Migration[7.0]
  def change
    %i[front_skills back_skills infra_skills other_skills].each do |table|
      add_column table, :work_experience, :boolean, default: false, null: false
      add_column table, :personal_experience, :boolean, default: false, null: false
    end
  end
end
