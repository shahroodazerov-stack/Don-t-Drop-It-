"""Second art review. Rebuild each species and geological form by ID."""

from forms import *
from conifers import *
from orchard import *
from deciduous import *
from tropics import *
from hedgerow import *
from blooms import *
from sward import *
from outcrop import *
from bluffs import *
from snags import *
from sonora import *
from icefields import *
from littoral import *
import wool


def build(ident, family, index, name, fn):
    if ident in wool.TREES:
        wool.TREES[ident]()
    elif ident == 730:
        butter_fir()
    elif 731 <= ident <= 732:
        [cathedral, spring_pine][ident - 731]()
    elif 733 <= ident <= 734:
        [snow_peak, heavy_snow][ident - 733]()
    elif 735 <= ident <= 736:
        [sea_wind, cedar_stand][ident - 735]()
    elif 737 <= ident <= 738:
        [apples, pear_spurs][ident - 737]()
    elif 739 <= ident <= 740:
        [lemon_fan, oranges][ident - 739]()
    elif 741 <= ident <= 742:
        [old_oak, flame_maple][ident - 741]()
    elif 743 <= ident <= 744:
        [bronze_beech, willow][ident - 743]()
    elif 745 <= ident <= 747:
        [birches, lombardy, sakura][ident - 745]()
    elif 748 <= ident <= 749:
        [coconut, bananas][ident - 748]()
    elif 750 <= ident <= 751:
        [cypress_column, stone_pine][ident - 750]()
    elif 752 <= ident <= 754:
        [olive_eyes, coppiced_plane, storm_snag][ident - 752]()
    elif ident == 755:
        winter_oak()
    elif 756 <= ident <= 757:
        [desert_acacia, baobab][ident - 756]()
    elif 758 <= ident <= 759:
        [dracaena, windthrow][ident - 758]()
    elif 760 <= ident <= 761:
        [privet, hawthorn][ident - 760]()
    elif 762 <= ident <= 764:
        [blueberry, brambles, alpine_juniper][ident - 762]()
    elif 765 <= ident <= 767:
        [lavender, rhodo, broom][ident - 765]()
    elif 768 <= ident <= 770:
        [fern, palmetto, spiral_yew][ident - 768]()
    elif 771 <= ident <= 772:
        [rose_gate, ivy][ident - 771]()
    elif 773 <= ident <= 774:
        [frost_bush, sagebrush][ident - 773]()
    elif 775 <= ident <= 777:
        [daisies, sunflower, poppies][ident - 775]()
    elif ident == 778:
        rose_stem()
    elif 779 <= ident <= 781:
        [tulips, narcissus, crocus][ident - 779]()
    elif 782 <= ident <= 784:
        [lupines, bluebells, foxgloves][ident - 782]()
    elif 785 <= ident <= 786:
        [dandelion, edelweiss][ident - 785]()
    elif 787 <= ident <= 789:
        [iris, clover, snowdrops][ident - 787]()
    elif 790 <= ident <= 792:
        [pasture, verge, windgrass][ident - 790]()
    elif 793 <= ident <= 795:
        [wheat, rushes, cattails][ident - 793]()
    elif 796 <= ident <= 799:
        [pampas, sedge, swath, ruts][ident - 796]()
    elif 800 <= ident <= 804:
        [gravel, skipping, erratic, lichen, split_granite][ident - 800]()
    elif 805 <= ident <= 808:
        [stacking, fordstones, shale, quartz][ident - 805]()
    elif 809 <= ident <= 812:
        [amethyst, organ_pipes, slate, mushroom][ident - 809]()
    elif 813 <= ident <= 815:
        [gold_lode, iron_lode, peak_marker][ident - 813]()
    elif 816 <= ident <= 818:
        [mossy, talus, clinker][ident - 816]()
    elif ident == 819:
        fossil()
    elif 820 <= ident <= 822:
        [green_edge, alpine_elbow, mountain_shelf][ident - 820]()
    elif 823 <= ident <= 825:
        [rock_window, stairs, canyon_window][ident - 823]()
    elif 826 <= ident <= 828:
        [mesa, hoodoos, stack_at_sea][ident - 826]()
    elif 829 <= ident <= 831:
        [cavern, serac_wall, high_peak][ident - 829]()
    elif 832 <= ident <= 834:
        [stubble, rotten, hazel][ident - 832]()
    elif 835 <= ident <= 839:
        [polypores, windfall, billets, hollow_log, fallen_roots][ident - 835]()
    elif 840 <= ident <= 842:
        [saguaro, prickly, golden_barrel][ident - 840]()
    elif 843 <= ident <= 845:
        [yucca, agave, tumble][ident - 843]()
    elif 846 <= ident <= 847:
        [rabbitbrush, dune][ident - 846]()
    elif 848 <= ident <= 850:
        [drift, plough_bank, floe][ident - 848]()
    elif 851 <= ident <= 853:
        [icicle_row, gap, snow_pile][ident - 851]()
    elif ident == 854:
        cascade()
    elif 855 <= ident <= 856:
        [water_lily, lotus][ident - 855]()
    elif 857 <= ident <= 859:
        [kelp, duckweed, coral_fan][ident - 857]()
    else:
        raise ValueError((ident, name))


def finish(ident, family, index, name):
    source.model.info.setdefault("ground", 0)
