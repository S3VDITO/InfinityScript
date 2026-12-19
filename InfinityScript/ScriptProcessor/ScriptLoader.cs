namespace InfinityScript
{
    using System;
    using System.IO;
    using System.Linq;
    using System.Reflection;

    /// <summary>
    /// Discovers and instantiates player scripts. A script is any public,
    /// non-abstract class deriving from <see cref="BaseScript"/> with a public
    /// parameterless constructor, shipped as a managed DLL. The executing
    /// assembly itself is scanned too, so bundled scripts (e.g.
    /// <c>GameLogger</c>) load without a separate file.
    /// </summary>
    public class ScriptLoader
    {
        public static void Initialize()
        {
            LoadScripts();
        }

        public static void LoadScripts()
        {
            AppDomain.CurrentDomain.AssemblyResolve += CurrentDomain_AssemblyResolve;
            LoadAssembly(Assembly.GetExecutingAssembly());
            LoadAssemblies("scripts", "*.auto.dll");
        }

        /// <summary>Loads every assembly matching <paramref name="filter"/> in <paramref name="dir"/>.</summary>
        public static void LoadAssemblies(string dir, string filter)
        {
            foreach (string file in Directory.GetFiles(dir, filter, SearchOption.TopDirectoryOnly))
            {
                try
                {
                    // Read bytes up front: Assembly.Load keeps no lock on the
                    // file, so scripts can be replaced while the server runs.
                    byte[] rawAssembly = File.ReadAllBytes(file);
                    LoadAssembly(Assembly.Load(rawAssembly));
                }
                catch (Exception ex)
                {
                    Log.Error($"Error while loading {file}: {ex.Message}");
                }
            }
        }

        private static void LoadAssembly(Assembly assembly)
        {
            try
            {
                var scriptTypes = assembly
                    .GetTypes()
                    .Where(type => type.IsPublic && !type.IsAbstract && type.IsSubclassOf(typeof(BaseScript)))
                    .OrderBy(type => type.Name);

                foreach (Type type in scriptTypes)
                {
                    try
                    {
                        Log.Info($"Loading script {type.Name} v{assembly.GetName().Version}");
                        ScriptProcessor.AddScript((BaseScript)Activator.CreateInstance(type));
                    }
                    catch (Exception ex)
                    {
                                            // Full chain: TargetInvocationException alone hides the real cause.
                    Log.Error($"An error occurred during initialization of the script {type.Name}: {ex}");
                    }
                }
            }
            catch (ReflectionTypeLoadException ex)
            {
                Log.Error($"Assembly {assembly.GetName()} could not be loaded because of a loader exception: {ex.LoaderExceptions[0].Message}");
            }
        }

        private static Assembly CurrentDomain_AssemblyResolve(object sender, ResolveEventArgs args)
        {
            // Compatibility shim: scripts compiled against the old bundled
            // CitizenSHManager assembly resolve to this one instead.
            if (args.Name.Contains("CitizenSHManager"))
            {
                return Assembly.GetExecutingAssembly();
            }

            return AppDomain.CurrentDomain.GetAssemblies().FirstOrDefault(assembly => assembly.FullName == args.Name);
        }
    }
}
