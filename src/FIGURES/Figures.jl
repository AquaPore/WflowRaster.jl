module figures

using CairoMakie


include(raw"D:\JOE\MAIN\MODELS\WFLOW\WflowRaster.jl\src\Julia\RootDensity.jl")

Path_Plot = "D:\\JOE\\MAIN\\MODELS\\WFLOW\\WflowRaster.jl\\src\\FIGURES\\"

# Plotting parameters
ColourOption_No = 1
Linewidth       = 2
Markersize      = 12
height          = 200
labelsize       = 12
strokewidth =1.5
textcolor          = :blue
textsize           = 12
titlecolor         = :navyblue
titlesize          = 14.0
TextLabelSize      = 12
width              = height * 3.0
xgridstyle         = :dash
xgridvisible       = false
xlabelSize         = 15
xlabelpadding      = 5
xminortickalign    = 0.0
xminorticksvisible = true
xtickalign         = 0.9 # 0 is inside and 1 is outside
xticklabelrotation = π / 4.0
xticksize          = 10
xticksmirrored     = true
xtickwidt          = 0.5
xtrimspine         = false
yaxisposition      = :right
ygridstyle         = :dash
ygridvisible       = false
yminorticksvisible = true
yticksmirrored     = true
ytrimspine         = false

ylabelpadding      = xlabelpadding
ylabelsize         = xlabelSize
yminortickalign    = xminortickalign
ytickalign         = xtickalign
yticksize          = xticksize
ytickwidt          = xtickwidt


    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    #		FUNCTION : FIGURE_FEDDES
    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    function FIGURE_FEDDES(; Frwu_H0=0.02, Ψfeddes2=25.0, Ψfeddes3_Low=1000.0, Ψfeddes3_High=500.0, Ψfeddes4=8000.0)

        # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        #		FUNCTION : WATER_STRESS_FUNCTION
        # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
        function WATER_STRESS_FUNCTION(Ψ, Ψfeddes1, Ψfeddes2, Ψfeddes3, Ψfeddes4)
            if Ψfeddes3 < Ψ < Ψfeddes4
                return RootWaterUptake = (Ψ - Ψfeddes4) / (Ψfeddes3 - Ψfeddes4)

            elseif Ψ ≤ Ψfeddes1 || Ψ ≥ Ψfeddes4
                return RootWaterUptake = 0.0

            elseif Ψfeddes2 ≤ Ψ ≤ Ψfeddes3
                return RootWaterUptake = 1.0

            elseif Ψfeddes1 < Ψ < Ψfeddes2
                return RootWaterUptake = (Ψ - Ψfeddes1) / (Ψfeddes2 - Ψfeddes1)
            end # Ψ >= Ψfeddes3 && Ψ <= Ψfeddes4
        end  # function WATER_STRESS_FUNCTION
        # ............................................................

        #  For every ψ
        Ψ_Min_Log = log10(0.0001)
        Ψ_Max_Log = log10(1500_0.0)
        Ψ_Sim = 10.0 .^ (collect(Ψ_Min_Log:0.00001:Ψ_Max_Log))
        N_Ψ = length(Ψ_Sim)
        Ψ_Log = Array{Float64}(undef, N_Ψ)
        for iZ=1:N_Ψ
            Ψ_Log[iZ] = log1p(Ψ_Sim[iZ])
        end

        Ψticks = [0, 5, 10, 50, 100, 500, 100_0, 500_0, 1000_0, 1500_0] # cm

        #  For every ψ, calculate the water stress function
        RootWaterUptake_Low₁ = zeros(N_Ψ)
        RootWaterUptake_High₁ = zeros(N_Ψ)

        Ψfeddes1 = -Frwu_H0 * Ψfeddes2 / (1.0 - Frwu_H0)

        println("Ψfeddes1 = ", Ψfeddes1, " cm")

        for i in 1:N_Ψ
            RootWaterUptake_Low₁[i] = WATER_STRESS_FUNCTION(Ψ_Sim[i], Ψfeddes1, Ψfeddes2, Ψfeddes3_Low, Ψfeddes4)
            RootWaterUptake_High₁[i] = WATER_STRESS_FUNCTION(Ψ_Sim[i], Ψfeddes1, Ψfeddes2, Ψfeddes3_High, Ψfeddes4)
        end

        # Starting to plot
        CairoMakie.activate!(type="svg", pt_per_unit=1)
        Fig = Figure(figure_padding=10; fonts=(; regular="CMU Serif"),)

        Title = "Root Water Uptake Reductor Factor"

        Axis_Rwu = Axis(Fig[1, 1], xlabel=L"$ln(1+h)$ [cm]", ylabel=L"$f_{\mathrm{RWU}}(h) [-]$", title=Title, titlecolor=titlecolor, xticklabelrotation=xticklabelrotation, ylabelsize=ylabelsize, xlabelsize=xlabelSize, xticksize=xticksize, yticksize=yticksize, width=width, height=height, titlesize=titlesize, xgridvisible=xgridvisible, ygridvisible=ygridvisible, xminorticksvisible=xminorticksvisible, yminorticksvisible=yminorticksvisible, xtickwidth=xtickwidt, ytickwidth=ytickwidt, xtickalign=xtickalign, ytickalign=ytickalign, xticksmirrored=xticksmirrored, yticksmirrored=yticksmirrored, xtrimspine=xtrimspine, ytrimspine=ytrimspine, xgridstyle=xgridstyle, ygridstyle=ygridstyle, yminorticks=IntervalsBetween(5), xlabelpadding=xlabelpadding, ylabelpadding=ylabelpadding, xminortickalign=xminortickalign, yminortickalign=yminortickalign, titlefont="CMU Serif", xautolimitmargin=(0.05, 0.01), yautolimitmargin=(0.01, 0.1), yaxisposition=yaxisposition)

        Axis_Rwu.xticks = (-log1p.(Ψticks), string.(- Ψticks))


        lines!(Axis_Rwu, -log1p.(Ψ_Sim), RootWaterUptake_Low₁, linewidth=Linewidth, linestyle=:dash, color=:darkcyan, label=L"$Low \ atmosphere \ demand$")
        lines!(Axis_Rwu, -log1p.(Ψ_Sim), RootWaterUptake_High₁, linewidth=Linewidth, color=:darkblue, label=L"$High \ atmosphere \ demand$")

        textlabel!(Axis_Rwu, (-log1p(0.1), Frwu_H0+0.06), text=L"$$\mathfrak{f} _{\mathrm{RWU}_{h0}}$$", fontsize=TextLabelSize, strokecolor=:white, text_align=(:right, :bottom))

        textlabel!(Axis_Rwu, (-log1p(Ψfeddes2), 1), text=L"$H_{2}$", fontsize=TextLabelSize, text_align=(:center, :top))

        textlabel!(Axis_Rwu, (-log1p(Ψfeddes3_Low), 1), text=L"$H_{2_Low}$", fontsize=TextLabelSize, text_align=(:center, :top))

        textlabel!(Axis_Rwu, (-log1p(Ψfeddes3_High), 1), text=L"$H_{2_High}$", fontsize=TextLabelSize, text_align=(:center, :top))

        textlabel!(Axis_Rwu, (-log1p(Ψfeddes4), 0.02), text=L"$H_{4}$", fontsize=TextLabelSize, text_align=(:center, :bottom))

        Legend(Fig[2, 1], Axis_Rwu, framecolor=(:grey, 0.5), labelsize=labelsize, valign=:bottom, padding=5, tellheight=true, tellwidt=true, nbanks=2, backgroundcolor=:gray100)

        # General
        resize_to_layout!(Fig)
        trim!(Fig.layout)
        colgap!(Fig.layout, 10)
        rowgap!(Fig.layout, 10)

        Path = joinpath(Path_Plot, "Feddes_RootWaterUptake.svg")
        save(Path, Fig)
        display(Fig)

    return nothing
    end  # function: FIGURE_FEDDES
    # ------------------------------------------------------------------



    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    #		FUNCTION : rootdistribution
    # ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
    """Optimizing the value of RootDensityParam such that for the top soil of depth Zroot_Top we have ΔRdf_Top of roots and that it complies with the maximum depth"""
    function ROOT_DENSITY(; Zroot=300.0, ΔRdf_Top=0.5, Zroot_Top=30.0)

        Froot_Ticks = [0, 0.25, 0.5, 0.75, 1.0] # cm

        ∑ΔRootDensity, Z_Increment, ΔRootDensity = rootDensity.ROOT_DENSITY(;Zroot, ΔRdf_Top, Zroot_Top, SoilLayerThickness=[30.0, 100.0, 200, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0])

        # Plotting the root distribution
            CairoMakie.activate!(type="svg", pt_per_unit=1)
            Fig = Figure(figure_padding=10; fonts=(; regular="CMU Serif"),)
            Title = ""

            Axis_Root = Axis(Fig[1, 1], xlabel=L"$ \sum f_{\mathrm{ROOT}} \ [%]$", ylabel=L"$Z$ [cm]", title=Title, titlecolor=titlecolor, xticklabelrotation=xticklabelrotation, ylabelsize=ylabelsize, xlabelsize=xlabelSize, xticksize=xticksize, yticksize=yticksize, width=width*0.8, height=height, titlesize=titlesize, xgridvisible=xgridvisible, ygridvisible=ygridvisible, xminorticksvisible=xminorticksvisible, yminorticksvisible=yminorticksvisible, xtickwidth=xtickwidt, ytickwidth=ytickwidt, xtickalign=xtickalign, ytickalign=ytickalign, xticksmirrored=xticksmirrored, yticksmirrored=yticksmirrored, xtrimspine=xtrimspine, ytrimspine=ytrimspine, xgridstyle=xgridstyle, ygridstyle=ygridstyle, xminorticks = IntervalsBetween(5), yminorticks=IntervalsBetween(5), xlabelpadding=xlabelpadding, ylabelpadding=ylabelpadding, xminortickalign=xminortickalign, yminortickalign=yminortickalign, titlefont="CMU Serif", yaxisposition=:left, xautolimitmargin=(0., 0.05), yautolimitmargin=(0., 0.1),)

            Axis_Root.yreversed = true

            Axis_Root.xticks = (Froot_Ticks, string.(Int.(100 * Froot_Ticks)) .* "%")

            # lines!(Axis_Root, 100.0 * ΔRootDensity,  -Z_CellUp, linewidth=Linewidth, color=:darkblue, label=L"$Root \ Distribution$")
            lines!(Axis_Root, ∑ΔRootDensity, Z_Increment, linewidth=Linewidth, color=:darkgreen, label=L"$Root Distribution$")

            scatter!(Axis_Root, ΔRdf_Top, Zroot_Top, markersize = Markersize, color=:orangered4, strokecolor = :brown4, strokewidth=strokewidth,  label=L"$\mathfrak{f} _{\mathrm{RootTop}}$")
            lines!(Axis_Root, [Point(ΔRdf_Top,Zroot), Point(ΔRdf_Top, Zroot_Top)], color=:grey, linewidth=2.5, linestyle=:dash)
            lines!(Axis_Root, [Point(0,Zroot_Top), Point(ΔRdf_Top, Zroot_Top)], color=:grey, linewidth=2.5, linestyle=:dash)

            scatter!(Axis_Root, 1, Zroot, markersize = Markersize, color=:tan2, strokecolor = :brown4, strokewidth = strokewidth, label=L"$Z_{Root}$")


            Legend(Fig[2, 1], Axis_Root, framecolor=(:grey, 0.5), labelsize=labelsize, valign=:bottom, padding=5, tellheight=true, tellwidt=true, nbanks=3, backgroundcolor=:gray100)

            # General
                resize_to_layout!(Fig)
                trim!(Fig.layout)
                colgap!(Fig.layout, 10)
                rowgap!(Fig.layout, 10)

                Path = joinpath(Path_Plot, "RootDistribution.svg")
                save(Path, Fig)
                display(Fig)


    return nothing
    end  # function: ROOT_DISTRIBUTION
    # ------------------------------------------------------------------



end # module figures

