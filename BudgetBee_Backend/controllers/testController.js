const getHome = (req, res) => {
    res.send("Welcome to BudgetBee Backend 🚀");
};

const getAbout = (req, res) => {
    res.send("About BudgetBee Backend");
};

const getTest = (req, res) => {
    res.send("Test route is working fine");
}

module.exports = {
    getHome,
    getAbout,
    getTest
};