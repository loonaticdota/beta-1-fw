<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?= \Core\Security::escape($title); ?></title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-slate-900 text-slate-100 min-h-screen font-sans antialiased selection:bg-indigo-500 selection:text-white">
    <div class="max-w-4xl mx-auto px-4 py-12">
        <header class="text-center mb-12">
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-medium bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 mb-4">
                <span class="h-2 w-2 rounded-full bg-emerald-400 animate-pulse"></span>
                Beta-1 Engine Fully Deployed
            </span>
            <h1 class="text-4xl md:text-5xl font-extrabold tracking-tight bg-clip-text text-transparent bg-gradient-to-r from-indigo-400 via-purple-400 to-pink-400">
                Welcome to Your Hybrid MVC Space
            </h1>
            <p class="mt-3 text-lg text-slate-400 max-w-xl mx-auto">
                Arsitektur PHP Native ultra-ringan (~8 KB core), sangat cepat, aman, dan siap tempur untuk Web maupun RESTful API.
            </p>
        </header>

        <div class="grid grid-cols-2 md:grid-cols-4 gap-4 mb-12">
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-indigo-400">~8 KB</div>
                <div class="text-xs text-slate-400 mt-1">Core Size</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-purple-400">&lt; 5ms</div>
                <div class="text-xs text-slate-400 mt-1">Response Time</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-pink-400">JWT</div>
                <div class="text-xs text-slate-400 mt-1">Native Auth</div>
            </div>
            <div class="bg-slate-800/50 border border-slate-700/50 p-4 rounded-xl text-center">
                <div class="text-2xl font-bold text-emerald-400">PHP 8.2+</div>
                <div class="text-xs text-slate-400 mt-1">Engine Ready</div>
            </div>
        </div>

        <main class="bg-slate-800/40 border border-slate-700/60 rounded-2xl p-6 md:p-8 backdrop-blur-sm shadow-xl">
            <h2 class="text-xl font-bold text-white mb-6 flex items-center gap-2">ðŸ› ï¸ Langkah-Langkah Setup Selanjutnya (Next Milestones)</h2>
            <div class="space-y-6">
                <div class="flex gap-4">
                    <div class="flex-none w-8 h-8 rounded-full bg-indigo-500/20 text-indigo-400 flex items-center justify-center font-bold text-sm border border-indigo-500/30">1</div>
                    <div>
                        <h3 class="text-base font-semibold text-slate-200">Konfigurasi Environment Database</h3>
                        <p class="text-sm text-slate-400 mt-1">Salin data kredensial server target ke file <code class="bg-slate-800 px-1.5 py-0.5 rounded text-pink-400 text-xs">.env</code>.</p>
                    </div>
                </div>
                <div class="flex gap-4">
                    <div class="flex-none w-8 h-8 rounded-full bg-purple-500/20 text-purple-400 flex items-center justify-center font-bold text-sm border border-purple-500/30">2</div>
                    <div>
                        <h3 class="text-base font-semibold text-slate-200">Amankan & Ganti JWT Secret Key</h3>
                        <p class="text-sm text-slate-400 mt-1">Ubah variabel <code class="bg-slate-800 px-1.5 py-0.5 rounded text-pink-400 text-xs">JWT_SECRET</code> di dalam file <code class="text-slate-300">.env</code> produksi.</p>
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>
