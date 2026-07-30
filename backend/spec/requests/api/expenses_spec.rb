require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
    let!(:expense1) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.today) }
    let!(:expense2) { Expense.create!(description: "Taxi", amount: 50.00, category: transport_category, date: Date.today) }

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    # BUG-001: expenses must be ordered by date descending so the most recent appears first
    it "returns expenses ordered by date descending" do
      older_expense = Expense.create!(description: "Old Coffee", amount: 10.00, category: food_category, date: 7.days.ago)
      newer_expense = Expense.create!(description: "New Coffee", amount: 12.00, category: food_category, date: Date.today)

      get "/api/expenses"

      json = JSON.parse(response.body)
      dates = json.map { |e| Date.parse(e["date"]) }
      expect(dates).to eq(dates.sort.reverse)
    end

    it "returns the most recent expense first when expenses have different dates" do
      past_expense  = Expense.create!(description: "Old Lunch",    amount: 80.00, category: food_category,      date: 30.days.ago)
      today_expense = Expense.create!(description: "Today Dinner", amount: 120.00, category: transport_category, date: Date.today)

      get "/api/expenses"

      json = JSON.parse(response.body)
      dates = json.map { |e| Date.parse(e["date"]) }
      expect(dates.first).to be >= dates.last
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq(150.5)
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "rejects a future date" do
        future_params = {
          expense: {
            description: "Future expense",
            amount: 50.00,
            category_id: food_category.id,
            date: 1.day.from_now.to_date
          }
        }

        expect {
          post "/api/expenses", params: future_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Date cannot be in the future")
      end

      it "rejects a date far in the future" do
        future_params = {
          expense: {
            description: "Way future expense",
            amount: 75.00,
            category_id: food_category.id,
            date: 1.year.from_now.to_date
          }
        }

        expect {
          post "/api/expenses", params: future_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "PUT /api/expenses/:id" do
    let!(:expense) { Expense.create!(description: "Groceries", amount: 60.00, category: food_category, date: Date.today) }

    it "rejects updating an expense to a future date" do
      put "/api/expenses/#{expense.id}",
          params: { expense: { date: 1.day.from_now.to_date } },
          as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["errors"]).to include("Date cannot be in the future")
    end

    it "allows updating an expense to today" do
      put "/api/expenses/#{expense.id}",
          params: { expense: { date: Date.today } },
          as: :json

      expect(response).to have_http_status(:ok)
    end

    it "allows updating an expense to a past date" do
      put "/api/expenses/#{expense.id}",
          params: { expense: { date: 7.days.ago.to_date } },
          as: :json

      expect(response).to have_http_status(:ok)
    end
  end
end
