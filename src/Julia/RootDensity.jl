module rootDensity
	using Optim

    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    #		FUNCTION : rootdistribution
    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    """Optimizing the value of RootDensityParam such that for the top soil of depth Zroot_Top we have ΔRdf_Top of roots and that it complies with the maximum depth"""

    function ROOT_DENSITY(;Zroot=800.0, ΔRdf_Top=0.4, Zroot_Top=40.0, SoilLayerThickness=[30.0, 100.0, 200, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], 🎏_CumulativeRootDistribution=false)

        function ROOT_DENSITY_FUNCTION(;RootDensityParam, Z_Depth, Z_Surface, Zroot)
            RootDensityParam₂ = (1.0 - 10.0 ^ -RootDensityParam)
        return (RootDensityParam₂ ^ min(Z_Surface, Zroot) - RootDensityParam₂ ^ min(Z_Depth, Zroot)) / (1.0 - RootDensityParam₂ ^ Zroot)
        end # function ROOT_DENSITY_FUNCTION


        # Deriving the root density parameters, RootDensityParam, by optimisation
            function OF_ROOTDENSITY(;RootDensityParam, Zroot, Zroot_Top, ΔRdf_Top)
                return Of = abs(ROOT_DENSITY_FUNCTION(;RootDensityParam, Z_Depth=Zroot_Top, Z_Surface=0.0, Zroot) - ΔRdf_Top)
            end # function OF_ROOTDENSITY

            Optimization = Optim.optimize(RootDensityParam -> OF_ROOTDENSITY(; RootDensityParam, Zroot, Zroot_Top, ΔRdf_Top), 0.0, 20.0, Optim.GoldenSection())
            RootDensityParam = (Optim.minimizer(Optimization)[1])

            Error = abs(ROOT_DENSITY_FUNCTION(;RootDensityParam, Z_Depth=Zroot_Top, Z_Surface=0.0, Zroot) - ΔRdf_Top)

            println("ΔRdf_Top Error = $(Error) %")

        # Computing the cumulative root density function
            Z_Increment = collect(0.0:0.1:Zroot)
            N_increment = length(Z_Increment)

            ∑ΔRootDensity = fill(0.0::Float64, N_increment)

        for iZ = 1:N_increment
            ∑ΔRootDensity[iZ] = ROOT_DENSITY_FUNCTION(; RootDensityParam, Z_Depth=Z_Increment[iZ], Z_Surface=0.0, Zroot)
        end

        # Computting the root density function per cell
            N_SoilLayers = length(SoilLayerThickness)
            ΔRootDensity = fill(0.0::Float64, N_SoilLayers)

        ΔRootDensity[1] = ROOT_DENSITY_FUNCTION(; RootDensityParam, Z_Depth=SoilLayerThickness[1], Z_Surface=0.0, Zroot)

        for iZ = 2:N_SoilLayers
            ΔRootDensity[iZ] = ROOT_DENSITY_FUNCTION(; RootDensityParam, Z_Depth=SoilLayerThickness[iZ], Z_Surface=SoilLayerThickness[iZ-1], Zroot)
        end

        println("∑ΔRootDensity = $(sum(ΔRootDensity)) %")

        @show ΔRootDensity


    return ∑ΔRootDensity, Z_Increment, ΔRootDensity
    end  # function: ROOT_DISTRIBUTION
    # ------------------------------------------------------------------
end