const express = require('express');
const router = express.Router();
const { body, param, query, validationResult } = require('express-validator');
const supabase = require('../config/supabase');

// Get all servers (public)
router.get('/', async (req, res) => {
  try {
    let query = supabase
      .from('vpn_servers')
      .select('*')
      .order('country', { ascending: true });

    const { is_active, is_premium, country, protocol } = req.query;

    if (is_active !== undefined) {
      query = query.eq('is_active', is_active === 'true');
    }
    if (is_premium !== undefined) {
      query = query.eq('is_premium', is_premium === 'true');
    }
    if (country) {
      query = query.eq('country', country);
    }
    if (protocol) {
      query = query.eq('server_type', protocol);
    }

    const { data, error } = await query;

    if (error) {
      return res.status(500).json({ error: error.message });
    }

    res.json({ servers: data });
  } catch (error) {
    console.error('Get servers error:', error);
    res.status(500).json({ error: 'Failed to fetch servers' });
  }
});

// Get best server (auto-select)
router.get('/best', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('vpn_servers')
      .select('*')
      .eq('is_active', true)
      .eq('is_maintenance', false)
      .order('load', { ascending: true })
      .order('ping_ms', { ascending: true })
      .limit(1)
      .maybeSingle();

    if (error) {
      return res.status(500).json({ error: error.message });
    }

    if (!data) {
      return res.status(404).json({ error: 'No available servers' });
    }

    res.json({ server: data });
  } catch (error) {
    console.error('Get best server error:', error);
    res.status(500).json({ error: 'Failed to find best server' });
  }
});

// Get server by ID
router.get('/:id',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const { data, error } = await supabase
        .from('vpn_servers')
        .select('*')
        .eq('id', req.params.id)
        .maybeSingle();

      if (error) {
        return res.status(500).json({ error: error.message });
      }

      if (!data) {
        return res.status(404).json({ error: 'Server not found' });
      }

      res.json({ server: data });
    } catch (error) {
      console.error('Get server error:', error);
      res.status(500).json({ error: 'Failed to fetch server' });
    }
  }
);

// Create server (admin)
router.post('/',
  [
    body('name').notEmpty(),
    body('hostname').notEmpty(),
    body('ip_address').notEmpty(),
    body('country').notEmpty(),
    body('city').notEmpty(),
    body('country_code').isLength({ min: 2, max: 2 }),
  ],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const serverData = {
        name: req.body.name,
        hostname: req.body.hostname,
        ip_address: req.body.ip_address,
        port: req.body.port || 51820,
        country: req.body.country,
        city: req.body.city,
        country_code: req.body.country_code.toUpperCase(),
        latitude: req.body.latitude,
        longitude: req.body.longitude,
        server_type: req.body.server_type || 'wireguard',
        protocol: req.body.protocol || 'udp',
        is_active: req.body.is_active ?? true,
        is_premium: req.body.is_premium ?? false,
        is_maintenance: req.body.is_maintenance ?? false,
        public_key: req.body.public_key,
        features: req.body.features || [],
      };

      const { data, error } = await supabase
        .from('vpn_servers')
        .insert(serverData)
        .select()
        .single();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.status(201).json({ server: data });
    } catch (error) {
      console.error('Create server error:', error);
      res.status(500).json({ error: 'Failed to create server' });
    }
  }
);

// Update server
router.put('/:id',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const updateData = { ...req.body };
      delete updateData.id;
      delete updateData.created_at;

      const { data, error } = await supabase
        .from('vpn_servers')
        .update(updateData)
        .eq('id', req.params.id)
        .select()
        .maybeSingle();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      if (!data) {
        return res.status(404).json({ error: 'Server not found' });
      }

      res.json({ server: data });
    } catch (error) {
      console.error('Update server error:', error);
      res.status(500).json({ error: 'Failed to update server' });
    }
  }
);

// Delete server
router.delete('/:id',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const { error } = await supabase
        .from('vpn_servers')
        .delete()
        .eq('id', req.params.id);

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.json({ message: 'Server deleted' });
    } catch (error) {
      console.error('Delete server error:', error);
      res.status(500).json({ error: 'Failed to delete server' });
    }
  }
);

// Toggle server status
router.patch('/:id/status',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const { is_active } = req.body;

      const { data, error } = await supabase
        .from('vpn_servers')
        .update({ is_active })
        .eq('id', req.params.id)
        .select()
        .maybeSingle();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.json({ server: data });
    } catch (error) {
      console.error('Toggle status error:', error);
      res.status(500).json({ error: 'Failed to update status' });
    }
  }
);

// Set maintenance mode
router.patch('/:id/maintenance',
  [param('id').isUUID()],
  async (req, res) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    try {
      const { is_maintenance } = req.body;

      const { data, error } = await supabase
        .from('vpn_servers')
        .update({ is_maintenance })
        .eq('id', req.params.id)
        .select()
        .maybeSingle();

      if (error) {
        return res.status(400).json({ error: error.message });
      }

      res.json({ server: data });
    } catch (error) {
      console.error('Maintenance error:', error);
      res.status(500).json({ error: 'Failed to set maintenance mode' });
    }
  }
);

module.exports = router;
