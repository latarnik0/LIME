#include "lime_qml_controller.hpp"
#include "lime_core.hpp"

#include <QTimer>

LimeQmlController::LimeQmlController(QObject *parent)
    : QObject(parent)
{
	m_worker = std::thread([this]() { gather_data(m_state, m_mutex, m_run, 1000); });

	auto *timer = new QTimer(this);
	connect(timer, &QTimer::timeout, this, &LimeQmlController::refresh);
	timer->start(500);
	refresh();
}

LimeQmlController::~LimeQmlController()
{
	m_run = false;
	if (m_worker.joinable())
		m_worker.join();
}

void LimeQmlController::refresh()
{
	STATE snapshot;
	{
		std::lock_guard<std::mutex> lock(m_mutex);
		snapshot = m_state;
	}
	applyState(snapshot);
	emit statsChanged();
}

void LimeQmlController::applyState(const STATE &s)
{
	m_hostname = QString::fromStdString(s.sys.hostname);
	m_kernelVersion = QString::fromStdString(s.sys.kver);
	m_uptime = QString("%1:%2:%3")
	               .arg(s.proc.uptimeH, 2, 10, QChar('0'))
	               .arg(s.proc.uptimeM, 2, 10, QChar('0'))
	               .arg(s.proc.uptimeS, 2, 10, QChar('0'));
	m_cpuUsage = s.cpud.smoothUsage;
	m_cpuTemp = s.cpuTemp;

	m_perCoreUsage.clear();
	m_cpuFreqMhz = 0;
	for (const auto &core : s.cpud.cores)
	{
		m_perCoreUsage.push_back(core.usage);
		if (core.freqMhz > m_cpuFreqMhz)
			m_cpuFreqMhz = core.freqMhz;
	}

	if (s.battery.available)
	{
		m_battery = QString("BAT %1% %2%3")
		                .arg(s.battery.capacity)
		                .arg(QString::fromStdString(s.battery.status))
		                .arg(s.battery.acOnline ? " AC" : "");
	}
	else
	{
		m_battery = QStringLiteral("BAT N/A");
	}

	m_netRxBps = s.net.rxBps;
	m_netTxBps = s.net.txBps;
	m_diskReadBps = s.disks.readBps;
	m_diskWriteBps = s.disks.writeBps;

	m_ramUsage = s.mem.usg;
	m_ramTotalKb = static_cast<double>(s.mem.totKb);
	m_ramUsedKb = (s.mem.totKb > 0 && s.mem.avKb < s.mem.totKb)
	                  ? static_cast<double>(s.mem.totKb - s.mem.avKb)
	                  : 0.0;

	m_ramPillarHeights.clear();
	m_ramPillarHeights.reserve(NUMBER_OF_PILLARS);
	for (int y = 0; y < PILLAR_GRID_SIDE; ++y)
	{
		for (int x = 0; x < PILLAR_GRID_SIDE; ++x)
		{
			double height = 0.0;
			if (y < static_cast<int>(s.mem.pillarPlain.size()) &&
			    x < static_cast<int>(s.mem.pillarPlain[static_cast<std::size_t>(y)].size()))
				height = s.mem.pillarPlain[static_cast<std::size_t>(y)][static_cast<std::size_t>(x)];
			m_ramPillarHeights.push_back(height);
		}
	}

	m_gpuAvailable = s.gpu.available;
	m_gpuUsage = s.gpu.usage;
	m_gpuFreqMhz = s.gpu.freqMhz;
	m_gpuMemUsedMiB = s.gpu.memUsedMiB;
}

int LimeQmlController::ramGridSide() const
{
	return PILLAR_GRID_SIDE;
}

int LimeQmlController::ramPillarMax() const
{
	return MAX_HEIGHT_OF_PILLAR;
}
