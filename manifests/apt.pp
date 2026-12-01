# @summary
#  Configure the MariaDB repository for RHel and import the GPG keys.
#
# @param key
#   Where to find the GPG key.
#
# @param mirror
#   Mirror where the repo is.
#
# @param version
#   Version of MariaDB to use.
#
class mariadb_repo::apt (
  String $key     = 'https://mariadb.org/mariadb_release_signing_key.asc',
  String $mirror  = 'https://mirror.mva-n.net/mariadb',
  String $version = '1011',
) {
  if $facts['os']['family'] == 'Debian' {
    case $version {
      '105': {
        $release = '10.5'
      }
      '106': {
        $release = '10.6'
      }
      '1011': {
        $release = '10.11'
      }
      '113': {
        $release = '11.3'
      }
      '114': {
        $release = '11.4'
      }
      '118': {
        $release = '11.8'
      }
      '123': {
        $release = '12.3'
      }
      default: {
        fail("MariaDB is not supported on version ${version}")
      }
    }

    $distribution = downcase($facts['os']['name'])

    if versioncmp($facts['os']['release']['major'], '13') >= 0 {
      include apt

      apt::keyring { 'mariadb.asc':
        source => $key,
      }

      apt::source { "MariaDB-${release}":
        source_format => 'sources',
        location      => ["${mirror}/repo/${release}/${distribution}"],
        keyring       => '/etc/apt/keyrings/mariadb.asc',
        repos         => ['main'],
        release       => [$facts['os']['distro']['codename']],
        require       => Apt::Keyring['mariadb.asc'],
      }

      file { "${apt::sources_list_d}/MariaDB-${release}.list":
        ensure => absent,
        notify => Class['apt::update'],
      }
    } else {
      apt::source { "MariaDB-${release}":
        location => "${mirror}/repo/${release}/${distribution}",
        key      => {
          name   => 'mariadb.asc',
          source => $key,
        },
        repos    => 'main',
        release  => $facts['os']['distro']['codename'],
      }
    }
  } else {
    notice("mariadb_repo::apt does not support ${facts['os']['name']}.")
  }
}
