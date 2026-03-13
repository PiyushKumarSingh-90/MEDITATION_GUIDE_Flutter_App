const jwt = require('jsonwebtoken');
const User = require('../models/User');

// Generate JWT Token
const generateToken = (userId) => 
{
  return jwt.sign({ userId }, process.env.JWT_SECRET, { expiresIn: '1d' });
};




//Register a new user
const registerUser = async (req, res) => 
{
  try 
  {
    const { name, email, password } = req.body;

    if (!name || !email || !password) 
    {
      return res.status(400).json({ message: 'Please fill all fields' });
    }

    // Check if user already exists
    const userExists = await User.findOne({ email });

    if (userExists) 
    {
      return res.status(400).json({ message: 'User already exists' });
    }

    // Create user
    const user = await User.create({ name, email, password });

    if (user) 
    {
      res.status(201).json({ message: 'User registered successfully' });
    } 

    else 
    {
      res.status(400).json({ message: 'Invalid user data' });
    }

  } 
  
  catch (error) 
  {
    res.status(500).json({ message: 'Server error', error: error.message });
  }

};





// Login user & get token
const loginUser = async (req, res) => 
{
  try 
  {
    const { email, password } = req.body;

    if (!email || !password) 
    {
      return res.status(400).json({ message: 'Please fill all fields' });
    }

    // Find user by email
    const user = await User.findOne({ email });

    if (user && (await user.matchPassword(password))) 
    {
      const token = generateToken(user._id);

      res.json({
        message: 'Login successful',
        token,
        user: 
        {
          name: user.name,
          email: user.email,
        },
      });
    } 

    else 
    {
      res.status(401).json({ message: 'Invalid email or password' });
    }
  } 

  catch (error) 
  {
    res.status(500).json({ message: 'Server error', error: error.message });
  }
};



// Get user profile
const getProfile = async (req, res) => 
{
  try 
  {
    const user = req.user;

    if (user) 
    {
      res.json({
        name: user.name,
        email: user.email,
        createdAt: user.createdAt,
      });
    } 

    else 
    {
      res.status(404).json({ message: 'User not found' });
    }
    
  } 

  catch (error) 
  {
    res.status(500).json({ message: 'Server error', error: error.message });
  }

};

module.exports = { registerUser, loginUser, getProfile };
