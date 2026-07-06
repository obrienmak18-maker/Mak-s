const express = require('express');
const router = express.Router();
const supabase = require('../config/supabase');

// Get global stats
router.get('/global', async (req, res) => {
  try {
    const [usersCount, serversCount, connectionsCount] = await Promise.all([
      supabase.from('users').select('id', { count: 'exact', head: true }),
      supabase.from('vpn_servers').select('id', { count: 'exact', head: true }),
      supabase.from('connection_history').select('id', { count: 'exact', head: true }),
    ]);

    const { data: totalData } = await supabase
      .from('user_statistics')
      .select('total_bytes_uploaded, total_bytes_downloaded, total_time_seconds');

    const totals = totalData?.reduce((acc, stat) => ({
      total_bytes_uploaded: acc.total_bytes_uploaded + (stat.total_bytes_uploaded || 0),
      total_bytes_downloaded: acc.total_bytes_downloaded + (stat.total_bytes_downloaded || 0),
      total_time_seconds: acc.total_time_seconds + (stat.total_time_seconds || 0),
    }), { total_bytes_uploaded: 0, total_bytes_downloaded: 0, total_time_seconds: 0 });

    res.json({
      total_users: usersCount.count || 0,
      total_servers: serversCount.count || 0,
      total_connections: connectionsCount.count || 0,
      ...totals,
    });
  } catch (error) {
    console.error('Get global stats error:', error);
    res.status(500).json({ error: 'Failed to fetch global stats' });
  }
});

// Get user stats
router.get('/user', async (req, res) => {
  const userId = req.user.id;

  try {
    const { data, error } = await supabase
      .from('user_statistics')
      .select('*')
      .eq('user_id', userId)
      .maybeSingle();

    if (error) {
      return res.status(500).json({ error: error.message });
    }

    res.json({ stats: data || {} });
  } catch (error) {
    console.error('Get user stats error:', error);
    res.status(500).json({ error: 'Failed to fetch user stats' });
  }
});

// Get server stats
router.get('/server/:id', async (req, res) => {
  try {
    const { data, error } = await supabase
      .from('connection_history')
      .select('bytes_uploaded, bytes_downloaded, duration_seconds')
      .eq('server_id', req.params.id);

    if (error) {
      return res.status(500).json({ error: error.message });
    }

    const totals = data?.reduce((acc, conn) => ({
      bytes_uploaded: acc.bytes_uploaded + (conn.bytes_uploaded || 0),
      bytes_downloaded: acc.bytes_downloaded + (conn.bytes_downloaded || 0),
      total_connections: acc.total_connections + 1,
    }), { bytes_uploaded: 0, bytes_downloaded: 0, total_connections: 0 });

    res.json({ stats: totals });
  } catch (error) {
    console.error('Get server stats error:', error);
    res.status(500).json({ error: 'Failed to fetch server stats' });
  }
});

module.exports = router;
