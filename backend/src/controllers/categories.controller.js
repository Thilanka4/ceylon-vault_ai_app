const CategoryModel = require('../models/category.model');

async function getAll(req, res, next) {
    try {
        const categories = await CategoryModel.findAll();
        res.json(categories);
    } catch (err) {
        next(err);
    }
}

module.exports = { getAll };
