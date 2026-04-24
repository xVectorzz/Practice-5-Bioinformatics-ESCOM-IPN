import numpy as np
import matplotlib.pyplot as plt
import os

# Function to read and clean GROMACS XVG files
def read_xvg(filename):
    """
    Reads a GROMACS .xvg file, skipping header comments and extracting data.
    """
    data = []
    with open(filename, 'r') as f:
        for line in f:
            # Skip comments and metadata lines starting with # or @
            if line.startswith(('#', '@')):
                continue
            try:
                # Convert line to a list of floats
                values = [float(val) for val in line.split()]
                data.append(values)
            except ValueError:
                # Skip any lines that are not data
                continue

    if not data:
        print(f"Error: No data found in {filename}. Check the file format.")
        return None, None

    # Convert the list of lists into a numpy array
    data = np.array(data)
    
    # First column is X-axis (Time or Residue), rest are data series (Y-axis)
    x_axis = data[:, 0]
    series = data[:, 1:]
    
    return x_axis, series

# --- Function for Time-based Plots (RMSD, Rg, SASA) ---
def plot_time_based_xvg(filename, title, ylabel, series_labels):
    time, series = read_xvg(filename)
    
    if time is None:
        return

    # Convert time from ps to ns
    time_ns = time / 1000.0

    plt.figure(figsize=(10, 6))
    
    # Plot each data series
    for i in range(series.shape[1]):
        plt.plot(time_ns, series[:, i], label=series_labels[i])
        
    plt.title(title, fontsize=16)
    plt.xlabel("Time (ns)", fontsize=14)
    plt.ylabel(ylabel, fontsize=14)
    plt.grid(True, linestyle='--', alpha=0.7)
    plt.legend(fontsize=12)
    
    # Save the figure as PNG
    png_filename = filename.replace('.xvg', '.png')
    plt.savefig(png_filename, bbox_inches='tight')
    plt.close()
    print(f"Plot saved to {png_filename}")

# --- NEW FUNCTION for RMSF Plot (Residue vs. Fluctuation) ---
def plot_rmsf(filename='rmsf.xvg'):
    residues, rmsf_values = read_xvg(filename)

    if residues is None:
        return

    # RMSF values are typically in the first column of the series data
    rmsf = rmsf_values[:, 0]
    
    plt.figure(figsize=(12, 6))
    
    # Plot as a bar or line chart against residue index
    plt.plot(residues, rmsf, label='RMSF', color='C1')
    
    plt.title('Root Mean Square Fluctuation (RMSF) per Residue', fontsize=16)
    plt.xlabel("Residue Index", fontsize=14)
    plt.ylabel('RMSF (nm)', fontsize=14)
    plt.grid(True, linestyle='--', alpha=0.7)
    plt.legend(fontsize=12)
    
    png_filename = filename.replace('.xvg', '.png')
    plt.savefig(png_filename, bbox_inches='tight')
    plt.close()
    print(f"Plot saved to {png_filename}")

# --- Main Execution ---

if __name__ == "__main__":
    
    print("--- Starting Time-Based Plots ---")
    
    # 1. RMSD Plot (rmsd.xvg)
    plot_time_based_xvg(
        filename='rmsd.xvg',
        title='Root Mean Square Deviation (RMSD)',
        ylabel='RMSD (nm)',
        series_labels=['Protein vs. Initial Structure']
    )

    # 2. Radius of Gyration (gyrate.xvg)
    # The file contains Rg(x), Rg(y), Rg(z) and Total Rg. We will plot Total Rg (last column).
    time_rg, series_rg = read_xvg('gyrate.xvg')
    if time_rg is not None:
        time_rg_ns = time_rg / 1000.0
        plt.figure(figsize=(10, 6))
        
        # Plotting the Total Rg (last column, index -1)
        plt.plot(time_rg_ns, series_rg[:, -1], label='Total Radius of Gyration ($\mathrm{R}_{\mathrm{g}}$)')
        plt.title('Radius of Gyration ($\mathrm{R}_{\mathrm{g}}$)', fontsize=16)
        plt.xlabel("Time (ns)", fontsize=14)
        plt.ylabel('$\mathrm{R}_{\mathrm{g}}$ (nm)', fontsize=14)
        plt.grid(True, linestyle='--', alpha=0.7)
        plt.legend(fontsize=12)
        plt.savefig('gyrate.png', bbox_inches='tight')
        plt.close()
        print("Plot saved to gyrate.png")

    # 3. SASA Plot (sasa.xvg)
    plot_time_based_xvg(
        filename='sasa.xvg',
        title='Solvent Accessible Surface Area (SASA)',
        ylabel='SASA ($\mathrm{nm}^2$)',
        series_labels=['Total SASA']
    )
    
    print("\n--- Starting Residue-Based Plot (RMSF) ---")
    
    # 4. RMSF Plot (rmsf.xvg)
    plot_rmsf()
    
    print("\nTodos los análisis han sido graficados y guardados como .png.")