const express = require('express');
const router = express.Router();
const { body, param, validationResult } = require('express-validator');
const supabase = require('../config/supabase');
const { v4: uuidv4 } = require('uuid');

// Get user profiles
router.get('/', async (req, res) => {
  const userId = req.user.id;

  try {
    const { data, error } = await supabase
      .from('vpn_profiles')
      .select(`
        *,
        vpn_servers (id, name, country, city)
      `)
      .eq('user_id', userId)
      .order('created_at', { ascending: false });

    if (error) {
      return res.status(500).json({ error: error.message });
    }

    res.json({ profiles: data });
  } catch (error) {
    console.error('Get profiles error:', error);
    res.status(500).json({ error: 'Failed to fetch profiles' });
  }
});

// Create profile
router.post('/',
  [
    body('name').notEmpty().withMessage('Name is required'),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const userId = req.user.id;

    try {
      const profileData = {
        id: uuidv4(),
        user_id: userId,
        name: req.body.name,
        server_id: req.body.server_id,
        protocol: req.body.protocol || 'wireguard',
        config_data: req.body.config_data || {},
        is_favorite: false,
      };

      const { data, error } = await supabase
        .from('vpn_profiles')
        .insert(profileData)
        .select()
        .single();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.status(201).json({ profile: data });
    } catch (error) {
      console.error('Create profile error:', error);
      res.status(500).json({ error: 'Failed to create profile' });
    }
  }
);

// Update profile
router.put('/:id',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const userId = req.user.id;

    try {
      const allowedUpdates = ['name', 'server_id', 'protocol', 'config_data', 'is_favorite'];
      const updateData = {};

      for (const field of allowedUpdates) {
        if (req.body[field] !== undefined) {
          updateData[field] = req.body[field];
        }
      }

      const { data, error } = await supabase
        .from('vpn_profiles')
        .update(updateData)
        .eq('id', req.params.id)
        .eq('user_id', userId)
        .select()
        .maybeSingle();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      if (!data) {
        return res.status(404).json({ error: 'Profile not found' });
      }

      res.json({ profile: data });
    } catch (error) {
      console.error('Update profile error:', error);
      res.status(500).json({ error: 'Failed to update profile' });
    }
  }
);

// Delete profile
router.delete('/:id',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const userId = req.user.id;

    try {
      const { error } = await supabase
        .from('vpn_profiles')
        .delete()
        .eq('id', req.params.id)
        .eq('user_id', userId);

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.json({ message: 'Profile deleted' });
    } catch (error) {
      console.error('Delete profile error:', error);
      res.status(500).json({ error: 'Failed to delete profile' });
    }
  }
);

// Duplicate profile
router.post('/:id/duplicate',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const userId = req.user.id;

    try {
      const { data: original, error: fetchError } = await supabase
        .from('vpn_profiles')
        .select('*')
        .eq('id', req.params.id)
        .eq('user_id', userId)
        .maybeSingle();

      if (fetchError || !original) {
        return res.status(404).json({ error: 'Profile not found' });
      }

      const newProfile = {
        id: uuidv4(),
        user_id: userId,
        name: `${original.name} (Copy)`,
        server_id: original.server_id,
        protocol: original.protocol,
        config_data: original.config_data,
        is_favorite: false,
      };

      const { data, error } = await supabase
        .from('vpn_profiles')
        .insert(newProfile)
        .select()
        .single();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.status(201).json({ profile: data });
    } catch (error) {
      console.error('Duplicate profile error:', error);
      res.status(500).json({ error: 'Failed to duplicate profile' });
    }
  }
);

// Import profile from .monvpn
router.post('/import',
  [body('profile_data').notEmpty()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const userId = req.user.id;

    try {
      const importData = req.body.profile_data;

      if (importData.type !== 'monvpn') {
        return res.status(400).json({ error: 'Invalid profile format' });
      }

      const profileData = {
        id: uuidv4(),
        user_id: userId,
        name: importData.profile?.name || 'Imported Profile',
        protocol: importData.profile?.protocol || 'wireguard',
        config_data: importData.profile?.config || {},
        is_favorite: false,
      };

      const { data, error } = await supabase
        .from('vpn_profiles')
        .insert(profileData)
        .select()
        .single();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.status(201).json({ profile: data });
    } catch (error) {
      console.error('Import profile error:', error);
      res.status(500).json({ error: 'Failed to import profile' });
    }
  }
);

module.exports = router;
