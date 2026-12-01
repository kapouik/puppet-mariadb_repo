require 'spec_helper'
describe 'mariadb_repo::apt' do
  debian_os = on_supported_os.select { |_, f| f[:os]['family'] == 'Debian' }
  unless debian_os.key?('debian-13-x86_64')
    trixie = Marshal.load(Marshal.dump(debian_os['debian-12-x86_64']))
    trixie[:os]['release'] = { 'full' => '13.0', 'major' => '13' }
    trixie[:os]['distro']['codename'] = 'trixie'
    debian_os['debian-13-x86_64'] = trixie
  end

  debian_os.each do |os, facts|
    context "on #{os}" do
      let(:facts) { facts }

      it { is_expected.to compile.with_all_deps }
      it {
        is_expected.to contain_apt__keyring('mariadb.asc')
          .with_source('https://mariadb.org/mariadb_release_signing_key.asc')
      }
      it { is_expected.to contain_file('/etc/apt/keyrings/mariadb.asc') }
      it { is_expected.not_to contain_apt__key('Add key: 177F4010FE56CA3336300305F1656F24C74CD1D8 from Apt::Source MariaDB-10.11') }

      if facts[:os]['release']['major'].to_i >= 13
        it { is_expected.to contain_apt__source('MariaDB-10.11').with_source_format('sources') }
        it {
          is_expected.to contain_file('/etc/apt/sources.list.d/MariaDB-10.11.sources')
            .with_content(%r{^Signed-By: /etc/apt/keyrings/mariadb\.asc$})
            .with_content(%r{^Components: main$})
            .with_content(%r{^Suites: #{facts[:os]['distro']['codename']}$})
        }
        it { is_expected.to contain_file('/etc/apt/sources.list.d/MariaDB-10.11.list').with_ensure('absent') }
      else
        it { is_expected.to contain_apt__setting('list-MariaDB-10.11').with_content(%r{signed-by=/etc/apt/keyrings/mariadb\.asc}) }
        it { is_expected.not_to contain_file('/etc/apt/sources.list.d/MariaDB-10.11.sources') }
      end
    end
  end
end
