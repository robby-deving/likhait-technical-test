class Api::ExpensesController < ApplicationController
  PER_PAGE = 10

  def index
    expenses = Expense.includes(:category).order(date: :desc, created_at: :desc)

    if params[:year].present? && params[:month].present?
      year  = params[:year].to_i
      month = params[:month].to_i

      start_date = Date.new(year, month, 1)
      end_date   = start_date.end_of_month

      expenses = expenses.where(date: start_date..end_date)
    elsif params[:year].present?
      year       = params[:year].to_i
      start_date = Date.new(year, 1, 1)
      end_date   = Date.new(year, 12, 31)

      expenses = expenses.where(date: start_date..end_date)
    end

    per_page    = [[1, (params[:per_page] || PER_PAGE).to_i].max, 100].min
    page        = [1, (params[:page] || 1).to_i].max
    total_count = expenses.count
    total_pages = (total_count / per_page.to_f).ceil

    paginated = expenses.offset((page - 1) * per_page).limit(per_page)

    render json: {
      expenses: paginated.map { |expense| format_expense(expense) },
      pagination: {
        current_page: page,
        per_page:     per_page,
        total_count:  total_count,
        total_pages:  total_pages
      }
    }
  end

  def create
    expense = Expense.new(expense_params)

    if expense.save
      render json: format_expense(expense), status: :created
    else
      render json: { errors: expense.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    expense = Expense.find(params[:id])

    if expense.update(expense_params)
      render json: format_expense(expense)
    else
      render json: { errors: expense.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    expense = Expense.find(params[:id])
    expense.destroy
    head :no_content
  end

  private

  def expense_params
    params.require(:expense).permit(:description, :amount, :category_id, :date)
  end

  def format_expense(expense)
    {
      id: expense.id,
      description: expense.description,
      amount: expense.amount.to_f,
      category: expense.category.name,
      date: expense.date.to_s,
      created_at: expense.created_at,
      updated_at: expense.updated_at
    }
  end
end
