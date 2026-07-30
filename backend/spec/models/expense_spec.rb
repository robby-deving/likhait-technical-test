require 'rails_helper'

RSpec.describe Expense, type: :model do
  subject(:expense) { build(:expense) }

  describe 'associations' do
    it { is_expected.to belong_to(:category) }
  end

  describe 'validations' do
    it { is_expected.to validate_presence_of(:date) }
  end

  describe 'date cannot be in the future' do
    context 'with today\'s date' do
      it 'is valid' do
        expense.date = Date.today
        expect(expense).to be_valid
      end
    end

    context 'with a past date' do
      it 'is valid' do
        expense.date = 1.day.ago.to_date
        expect(expense).to be_valid
      end

      it 'is valid with a date far in the past' do
        expense.date = 1.year.ago.to_date
        expect(expense).to be_valid
      end
    end

    context 'with a future date' do
      it 'is invalid' do
        expense.date = 1.day.from_now.to_date
        expect(expense).not_to be_valid
      end

      it 'adds a descriptive error message' do
        expense.date = 1.day.from_now.to_date
        expense.valid?
        expect(expense.errors[:date]).to include('cannot be in the future')
      end

      it 'is invalid with a date far in the future' do
        expense.date = 1.year.from_now.to_date
        expect(expense).not_to be_valid
      end
    end
  end
end
