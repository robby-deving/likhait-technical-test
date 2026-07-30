require 'rails_helper'

RSpec.describe 'Api::Categories', type: :request do
  describe 'GET /api/categories' do
    let!(:food)      { create(:category, name: 'Food') }
    let!(:transport) { create(:category, name: 'Transport') }
    let!(:supplies)  { create(:category, name: 'Supplies') }

    it 'returns all categories' do
      get '/api/categories'

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json.length).to eq(3)
      expect(json.map { |c| c['name'] }).to include('Food', 'Transport', 'Supplies')
    end

    it 'returns categories in alphabetical order' do
      get '/api/categories'

      json = JSON.parse(response.body)
      expect(json.map { |c| c['name'] }).to eq(%w[Food Supplies Transport])
    end
  end

  describe 'POST /api/categories' do
    context 'with valid params' do
      let(:valid_params) { { category: { name: 'Entertainment' } } }

      it 'creates a new category' do
        expect {
          post '/api/categories', params: valid_params
        }.to change(Category, :count).by(1)
      end

      it 'returns the created category with status 201' do
        post '/api/categories', params: valid_params

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json['name']).to eq('Entertainment')
      end
    end

    context 'with invalid params — missing name' do
      it 'returns 422 with error messages' do
        post '/api/categories', params: { category: { name: '' } }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['errors']).to include("Name can't be blank")
      end
    end

    context 'with a duplicate name' do
      before { create(:category, name: 'Utilities') }

      it 'returns 422 with uniqueness error' do
        post '/api/categories', params: { category: { name: 'Utilities' } }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['errors']).to include('Name has already been taken')
      end

      it 'is case-insensitive for duplicates' do
        post '/api/categories', params: { category: { name: 'utilities' } }

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context 'with a name exceeding max length' do
      it 'returns 422' do
        post '/api/categories', params: { category: { name: 'A' * 101 } }

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json['errors']).to include('Name is too long (maximum is 100 characters)')
      end
    end
  end
end
