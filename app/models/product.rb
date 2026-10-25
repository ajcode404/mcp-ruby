class Product < ApplicationRecord
    validates :name, presense: true
end
