const express = require('express');
const router = express.Router();
const { body, validationResult } = require('express-validator');
const supabase = require('../config/supabase');
const { generateToken } = require('../middlewares/auth');

// Register
router.post('/register',
  [
    body('email').isEmail().withMessage('Valid email required'),
    body('password').isLength({ min: 6 }).withMessage('Password must be at least 6 characters'),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { email, password, display_name } = req.body;

    try {
      const { data: authData, error: authError } = await supabase.auth.signUp({
        email,
        password,
      });

      if (authError) {
        return res.status(400).json({
          error: {
            message: authError.message,
            code: 'REGISTRATION_FAILED',
          },
        });
      }

      // Create user profile
      if (authData.user) {
        await supabase.from('users').insert({
          id: authData.user.id,
          email: email,
          display_name: display_name || null,
          subscription_tier: 'free',
          is_active: true,
        });

        // Create initial stats
        await supabase.from('user_statistics').insert({
          user_id: authData.user.id,
          total_connections: 0,
          total_time_seconds: 0,
          total_bytes_uploaded: 0,
          total_bytes_downloaded: 0,
        });

        const token = generateToken(authData.user);

        res.status(201).json({
          message: 'Registration successful',
          user: {
            id: authData.user.id,
            email: authData.user.email,
          },
          token,
        });
      }
    } catch (error) {
      console.error('Registration error:', error);
      res.status(500).json({
        error: {
          message: 'Registration failed',
          code: 'REGISTRATION_ERROR',
        },
      });
    }
  }
);

// Login
router.post('/login',
  [
    body('email').isEmail(),
    body('password').notEmpty(),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { email, password } = req.body;

    try {
      const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password,
      });

      if (error) {
        return res.status(401).json({
          error: {
            message: 'Invalid credentials',
            code: 'INVALID_CREDENTIALS',
          },
        });
      }

      const token = generateToken(data.user);

      res.json({
        message: 'Login successful',
        user: {
          id: data.user.id,
          email: data.user.email,
        },
        token,
        session: data.session,
      });
    } catch (error) {
      console.error('Login error:', error);
      res.status(500).json({
        error: {
          message: 'Login failed',
          code: 'LOGIN_ERROR',
        },
      });
    }
  }
);

// Forgot password
router.post('/forgot-password',
  [body('email').isEmail()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { email } = req.body;

    try {
      const { error } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: `${process.env.APP_URL}/reset-password`,
      });

      if (error) {
        return res.status(400).json({
          error: {
            message: error.message,
            code: 'RESET_FAILED',
          },
        });
      }

      res.json({ message: 'Password reset email sent' });
    } catch (error) {
      console.error('Password reset error:', error);
      res.status(500).json({
        error: {
          message: 'Password reset failed',
          code: 'RESET_ERROR',
        },
      });
    }
  }
);

// Refresh token
router.post('/refresh', async (req, res) => {
  const { refresh_token } = req.body;

  if (!refresh_token) {
    return res.status(400).json({
      error: {
        message: 'Refresh token required',
        code: 'MISSING_TOKEN',
      },
    });
  }

  try {
    const { data, error } = await supabase.auth.refreshSession({
      refresh_token,
    });

    if (error) {
      return res.status(401).json({
        error: {
          message: 'Invalid refresh token',
          code: 'INVALID_REFRESH_TOKEN',
        },
      });
    }

    res.json({
      token: data.session.access_token,
      refresh_token: data.session.refresh_token,
    });
  } catch (error) {
    console.error('Token refresh error:', error);
    res.status(500).json({
      error: {
        message: 'Token refresh failed',
        code: 'REFRESH_ERROR',
      },
    });
  }
});

module.exports = router;
