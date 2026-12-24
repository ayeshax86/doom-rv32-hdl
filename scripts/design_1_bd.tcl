
################################################################
# This is a generated script based on design: design_1
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################

namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

################################################################
# Check if script is running in correct Vivado version.
################################################################
set scripts_vivado_version 2024.2
set current_vivado_version [version -short]

if { [string first $scripts_vivado_version $current_vivado_version] == -1 } {
   puts ""
   if { [string compare $scripts_vivado_version $current_vivado_version] > 0 } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2042 -severity "ERROR" " This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Sourcing the script failed since it was created with a future version of Vivado."}

   } else {
     catch {common::send_gid_msg -ssname BD::TCL -id 2041 -severity "ERROR" "This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Please run the script in Vivado <$scripts_vivado_version> then open the design in Vivado <$current_vivado_version>. Upgrade the design by running \"Tools => Report => Report IP Status...\", then run write_bd_tcl to create an updated script."}

   }

   return 1
}

################################################################
# START
################################################################

# To test this script, run the following commands from Vivado Tcl console:
# source design_1_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# reg_file_wrapper, program_counter_wrapper, mux_writeData_wrapper, mux_pcUpdate_wrapper, mux_pcUpdate2_wrapper, mux_aluB_wrapper, mux_aluA_wrapper, inst_mem_wrapper, imm_gen_wrapper, data_mem_wrapper, control_wrapper, alu_logic_wrapper, alu_control_wrapper, adderPcPlusImm_wrapper, adderPcPlus4_wrapper

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xcvc1902-vsva2197-2MP-e-S
   set_property BOARD_PART xilinx.com:vck190:part0:3.3 [current_project]
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name design_1

# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne $design_name } {
      common::send_gid_msg -ssname BD::TCL -id 2001 -severity "INFO" "Changing value of <design_name> from <$design_name> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_gid_msg -ssname BD::TCL -id 2002 -severity "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq $design_name } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_gid_msg -ssname BD::TCL -id 2003 -severity "INFO" "Currently there is no design <$design_name> in project, so creating one..."

   create_bd_design $design_name

   common::send_gid_msg -ssname BD::TCL -id 2004 -severity "INFO" "Making design <$design_name> as current_bd_design."
   current_bd_design $design_name

}

common::send_gid_msg -ssname BD::TCL -id 2005 -severity "INFO" "Currently the variable <design_name> is equal to \"$design_name\"."

if { $nRet != 0 } {
   catch {common::send_gid_msg -ssname BD::TCL -id 2006 -severity "ERROR" $errMsg}
   return $nRet
}

set bCheckIPsPassed 1
##################################################################
# CHECK IPs
##################################################################
set bCheckIPs 1
if { $bCheckIPs == 1 } {
   set list_check_ips "\ 
xilinx.com:ip:util_vector_logic:2.0\
xilinx.com:ip:xlslice:1.0\
"

   set list_ips_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2011 -severity "INFO" "Checking if the following IPs exist in the project's IP catalog: $list_check_ips ."

   foreach ip_vlnv $list_check_ips {
      set ip_obj [get_ipdefs -all $ip_vlnv]
      if { $ip_obj eq "" } {
         lappend list_ips_missing $ip_vlnv
      }
   }

   if { $list_ips_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2012 -severity "ERROR" "The following IPs are not found in the IP Catalog:\n  $list_ips_missing\n\nResolution: Please add the repository containing the IP(s) to the project." }
      set bCheckIPsPassed 0
   }

}

##################################################################
# CHECK Modules
##################################################################
set bCheckModules 1
if { $bCheckModules == 1 } {
   set list_check_mods "\ 
reg_file_wrapper\
program_counter_wrapper\
mux_writeData_wrapper\
mux_pcUpdate_wrapper\
mux_pcUpdate2_wrapper\
mux_aluB_wrapper\
mux_aluA_wrapper\
inst_mem_wrapper\
imm_gen_wrapper\
data_mem_wrapper\
control_wrapper\
alu_logic_wrapper\
alu_control_wrapper\
adderPcPlusImm_wrapper\
adderPcPlus4_wrapper\
"

   set list_mods_missing ""
   common::send_gid_msg -ssname BD::TCL -id 2020 -severity "INFO" "Checking if the following modules exist in the project's sources: $list_check_mods ."

   foreach mod_vlnv $list_check_mods {
      if { [can_resolve_reference $mod_vlnv] == 0 } {
         lappend list_mods_missing $mod_vlnv
      }
   }

   if { $list_mods_missing ne "" } {
      catch {common::send_gid_msg -ssname BD::TCL -id 2021 -severity "ERROR" "The following module(s) are not found in the project: $list_mods_missing" }
      common::send_gid_msg -ssname BD::TCL -id 2022 -severity "INFO" "Please add source files for the missing module(s) above."
      set bCheckIPsPassed 0
   }
}

if { $bCheckIPsPassed != 1 } {
  common::send_gid_msg -ssname BD::TCL -id 2023 -severity "WARNING" "Will not continue with creation of design due to the error(s) above."
  return 3
}

##################################################################
# DESIGN PROCs
##################################################################



# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2090 -severity "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2091 -severity "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports

  # Create ports
  set clk_0 [ create_bd_port -dir I -type clk clk_0 ]
  set rst_0 [ create_bd_port -dir I -type rst rst_0 ]

  # Create instance: reg_file_wrapper_0, and set properties
  set block_name reg_file_wrapper
  set block_cell_name reg_file_wrapper_0
  if { [catch {set reg_file_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $reg_file_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: program_counter_wrap_0, and set properties
  set block_name program_counter_wrapper
  set block_cell_name program_counter_wrap_0
  if { [catch {set program_counter_wrap_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $program_counter_wrap_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: mux_writeData_wrapper_0, and set properties
  set block_name mux_writeData_wrapper
  set block_cell_name mux_writeData_wrapper_0
  if { [catch {set mux_writeData_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $mux_writeData_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: mux_pcUpdate_wrapper_0, and set properties
  set block_name mux_pcUpdate_wrapper
  set block_cell_name mux_pcUpdate_wrapper_0
  if { [catch {set mux_pcUpdate_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $mux_pcUpdate_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: mux_pcUpdate2_wrapper_0, and set properties
  set block_name mux_pcUpdate2_wrapper
  set block_cell_name mux_pcUpdate2_wrapper_0
  if { [catch {set mux_pcUpdate2_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $mux_pcUpdate2_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: mux_aluB_wrapper_0, and set properties
  set block_name mux_aluB_wrapper
  set block_cell_name mux_aluB_wrapper_0
  if { [catch {set mux_aluB_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $mux_aluB_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: mux_aluA_wrapper_0, and set properties
  set block_name mux_aluA_wrapper
  set block_cell_name mux_aluA_wrapper_0
  if { [catch {set mux_aluA_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $mux_aluA_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: inst_mem_wrapper_0, and set properties
  set block_name inst_mem_wrapper
  set block_cell_name inst_mem_wrapper_0
  if { [catch {set inst_mem_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $inst_mem_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: imm_gen_wrapper_0, and set properties
  set block_name imm_gen_wrapper
  set block_cell_name imm_gen_wrapper_0
  if { [catch {set imm_gen_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $imm_gen_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: data_mem_wrapper_0, and set properties
  set block_name data_mem_wrapper
  set block_cell_name data_mem_wrapper_0
  if { [catch {set data_mem_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $data_mem_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: control_wrapper_0, and set properties
  set block_name control_wrapper
  set block_cell_name control_wrapper_0
  if { [catch {set control_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $control_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: alu_logic_wrapper_0, and set properties
  set block_name alu_logic_wrapper
  set block_cell_name alu_logic_wrapper_0
  if { [catch {set alu_logic_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $alu_logic_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: alu_control_wrapper_0, and set properties
  set block_name alu_control_wrapper
  set block_cell_name alu_control_wrapper_0
  if { [catch {set alu_control_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $alu_control_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: adderPcPlusImm_wrapp_0, and set properties
  set block_name adderPcPlusImm_wrapper
  set block_cell_name adderPcPlusImm_wrapp_0
  if { [catch {set adderPcPlusImm_wrapp_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $adderPcPlusImm_wrapp_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: adderPcPlus4_wrapper_0, and set properties
  set block_name adderPcPlus4_wrapper
  set block_cell_name adderPcPlus4_wrapper_0
  if { [catch {set adderPcPlus4_wrapper_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2095 -severity "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $adderPcPlus4_wrapper_0 eq "" } {
     catch {common::send_gid_msg -ssname BD::TCL -id 2096 -severity "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: BEQ_flag, and set properties
  set BEQ_flag [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 BEQ_flag ]
  set_property -dict [list \
    CONFIG.C_OPERATION {and} \
    CONFIG.C_SIZE {1} \
  ] $BEQ_flag


  # Create instance: BNE_flag, and set properties
  set BNE_flag [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 BNE_flag ]
  set_property CONFIG.C_SIZE {1} $BNE_flag


  # Create instance: PC_plus_OFF_flag, and set properties
  set PC_plus_OFF_flag [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 PC_plus_OFF_flag ]
  set_property -dict [list \
    CONFIG.C_OPERATION {or} \
    CONFIG.C_SIZE {1} \
  ] $PC_plus_OFF_flag


  # Create instance: PC_plus_OFF_flag2, and set properties
  set PC_plus_OFF_flag2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 PC_plus_OFF_flag2 ]
  set_property -dict [list \
    CONFIG.C_OPERATION {or} \
    CONFIG.C_SIZE {1} \
  ] $PC_plus_OFF_flag2


  # Create instance: xlslice_0, and set properties
  set xlslice_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_0 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {19} \
    CONFIG.DIN_TO {15} \
  ] $xlslice_0


  # Create instance: xlslice_1, and set properties
  set xlslice_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_1 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {24} \
    CONFIG.DIN_TO {20} \
  ] $xlslice_1


  # Create instance: xlslice_2, and set properties
  set xlslice_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_2 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {11} \
    CONFIG.DIN_TO {7} \
  ] $xlslice_2


  # Create instance: xlslice_3, and set properties
  set xlslice_3 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_3 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {31} \
    CONFIG.DIN_TO {25} \
  ] $xlslice_3


  # Create instance: xlslice_4, and set properties
  set xlslice_4 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 xlslice_4 ]
  set_property -dict [list \
    CONFIG.DIN_FROM {14} \
    CONFIG.DIN_TO {12} \
  ] $xlslice_4


  # Create port connections
  connect_bd_net -net BEQ_flag_Res  [get_bd_pins BEQ_flag/Res] \
  [get_bd_pins PC_plus_OFF_flag/Op1]
  connect_bd_net -net BNE_flag_Res  [get_bd_pins BNE_flag/Res] \
  [get_bd_pins PC_plus_OFF_flag/Op2]
  connect_bd_net -net PC_plus_OFF_flag2_Res  [get_bd_pins PC_plus_OFF_flag2/Res] \
  [get_bd_pins mux_pcUpdate_wrapper_0/mux_pcUpdate_sel]
  connect_bd_net -net PC_plus_OFF_flag_Res  [get_bd_pins PC_plus_OFF_flag/Res] \
  [get_bd_pins PC_plus_OFF_flag2/Op1]
  connect_bd_net -net adderPcPlus4_wrapper_0_pcPlus4  [get_bd_pins adderPcPlus4_wrapper_0/pcPlus4] \
  [get_bd_pins mux_pcUpdate_wrapper_0/pcPlus4] \
  [get_bd_pins mux_writeData_wrapper_0/pcPlus4]
  connect_bd_net -net adderPcPlusImm_wrapp_0_pcPlusImm  [get_bd_pins adderPcPlusImm_wrapp_0/pcPlusImm] \
  [get_bd_pins mux_pcUpdate_wrapper_0/pcPlusOffset]
  connect_bd_net -net alu_control_wrapper_0_aluCtrl  [get_bd_pins alu_control_wrapper_0/aluCtrl] \
  [get_bd_pins alu_logic_wrapper_0/aluCtrl]
  connect_bd_net -net alu_control_wrapper_0_funct3  [get_bd_pins alu_control_wrapper_0/funct3] \
  [get_bd_pins alu_logic_wrapper_0/funct3] \
  [get_bd_pins data_mem_wrapper_0/funct3]
  connect_bd_net -net alu_logic_wrapper_0_nzero  [get_bd_pins alu_logic_wrapper_0/nzero] \
  [get_bd_pins BNE_flag/Op2]
  connect_bd_net -net alu_logic_wrapper_0_result  [get_bd_pins alu_logic_wrapper_0/result] \
  [get_bd_pins data_mem_wrapper_0/address] \
  [get_bd_pins mux_pcUpdate2_wrapper_0/jalrTarget] \
  [get_bd_pins mux_writeData_wrapper_0/aluResult]
  connect_bd_net -net alu_logic_wrapper_0_zero  [get_bd_pins alu_logic_wrapper_0/zero] \
  [get_bd_pins BEQ_flag/Op2]
  connect_bd_net -net clk_0_1  [get_bd_ports clk_0] \
  [get_bd_pins data_mem_wrapper_0/clk] \
  [get_bd_pins program_counter_wrap_0/clk] \
  [get_bd_pins reg_file_wrapper_0/clk]
  connect_bd_net -net control_wrapper_0_aluOp  [get_bd_pins control_wrapper_0/aluOp] \
  [get_bd_pins alu_control_wrapper_0/aluOp]
  connect_bd_net -net control_wrapper_0_aluSrcA  [get_bd_pins control_wrapper_0/aluSrcA] \
  [get_bd_pins mux_aluA_wrapper_0/mux_aluA_sel]
  connect_bd_net -net control_wrapper_0_aluSrcB  [get_bd_pins control_wrapper_0/aluSrcB] \
  [get_bd_pins mux_aluB_wrapper_0/mux_aluB_sel]
  connect_bd_net -net control_wrapper_0_branch  [get_bd_pins control_wrapper_0/branch] \
  [get_bd_pins BNE_flag/Op1] \
  [get_bd_pins BEQ_flag/Op1]
  connect_bd_net -net control_wrapper_0_f  [get_bd_pins control_wrapper_0/f] \
  [get_bd_pins alu_control_wrapper_0/f]
  connect_bd_net -net control_wrapper_0_jump  [get_bd_pins control_wrapper_0/jump] \
  [get_bd_pins PC_plus_OFF_flag2/Op2]
  connect_bd_net -net control_wrapper_0_memRead  [get_bd_pins control_wrapper_0/memRead] \
  [get_bd_pins data_mem_wrapper_0/memRead]
  connect_bd_net -net control_wrapper_0_memWrite  [get_bd_pins control_wrapper_0/memWrite] \
  [get_bd_pins data_mem_wrapper_0/memWrite]
  connect_bd_net -net control_wrapper_0_mux_jalrTarget_sel  [get_bd_pins control_wrapper_0/mux_jalrTarget_sel] \
  [get_bd_pins mux_pcUpdate2_wrapper_0/mux_pcUpdate2_sel]
  connect_bd_net -net control_wrapper_0_mux_writeData_sel  [get_bd_pins control_wrapper_0/mux_writeData_sel] \
  [get_bd_pins mux_writeData_wrapper_0/mux_writeData_sel]
  connect_bd_net -net control_wrapper_0_regWrite  [get_bd_pins control_wrapper_0/regWrite] \
  [get_bd_pins reg_file_wrapper_0/regWrite]
  connect_bd_net -net data_mem_wrapper_0_readData  [get_bd_pins data_mem_wrapper_0/readData] \
  [get_bd_pins mux_writeData_wrapper_0/readData]
  connect_bd_net -net imm_gen_wrapper_0_imm_out  [get_bd_pins imm_gen_wrapper_0/imm_out] \
  [get_bd_pins adderPcPlusImm_wrapp_0/offset] \
  [get_bd_pins mux_aluB_wrapper_0/imm]
  connect_bd_net -net inst_mem_wrapper_0_instruction  [get_bd_pins inst_mem_wrapper_0/instruction] \
  [get_bd_pins xlslice_0/Din] \
  [get_bd_pins xlslice_1/Din] \
  [get_bd_pins xlslice_2/Din] \
  [get_bd_pins xlslice_4/Din] \
  [get_bd_pins xlslice_3/Din] \
  [get_bd_pins control_wrapper_0/instruction] \
  [get_bd_pins imm_gen_wrapper_0/instruction]
  connect_bd_net -net mux_aluA_wrapper_0_mux_aluA_out  [get_bd_pins mux_aluA_wrapper_0/mux_aluA_out] \
  [get_bd_pins alu_logic_wrapper_0/aluA]
  connect_bd_net -net mux_aluB_wrapper_0_mux_aluB_out  [get_bd_pins mux_aluB_wrapper_0/mux_aluB_out] \
  [get_bd_pins alu_logic_wrapper_0/aluB]
  connect_bd_net -net mux_pcUpdate2_wrapper_0_mux_pcUpdate2_out  [get_bd_pins mux_pcUpdate2_wrapper_0/mux_pcUpdate2_out] \
  [get_bd_pins program_counter_wrap_0/pcUpdate]
  connect_bd_net -net mux_pcUpdate_wrapper_0_mux_pcUpdate_out  [get_bd_pins mux_pcUpdate_wrapper_0/mux_pcUpdate_out] \
  [get_bd_pins mux_pcUpdate2_wrapper_0/from_mux_pcUpdate]
  connect_bd_net -net mux_writeData_wrapper_0_mux_writeData_out  [get_bd_pins mux_writeData_wrapper_0/mux_writeData_out] \
  [get_bd_pins reg_file_wrapper_0/writeData]
  connect_bd_net -net program_counter_wrap_0_pc  [get_bd_pins program_counter_wrap_0/pc] \
  [get_bd_pins adderPcPlus4_wrapper_0/pc] \
  [get_bd_pins adderPcPlusImm_wrapp_0/pc] \
  [get_bd_pins inst_mem_wrapper_0/readAddress] \
  [get_bd_pins mux_aluA_wrapper_0/pc]
  connect_bd_net -net reg_file_wrapper_0_readData1  [get_bd_pins reg_file_wrapper_0/readData1] \
  [get_bd_pins mux_aluA_wrapper_0/rs1]
  connect_bd_net -net reg_file_wrapper_0_readData2  [get_bd_pins reg_file_wrapper_0/readData2] \
  [get_bd_pins data_mem_wrapper_0/writeData] \
  [get_bd_pins mux_aluB_wrapper_0/rs2]
  connect_bd_net -net rst_0_1  [get_bd_ports rst_0] \
  [get_bd_pins program_counter_wrap_0/rst]
  connect_bd_net -net xlslice_0_Dout  [get_bd_pins xlslice_0/Dout] \
  [get_bd_pins reg_file_wrapper_0/readReg1]
  connect_bd_net -net xlslice_1_Dout  [get_bd_pins xlslice_1/Dout] \
  [get_bd_pins reg_file_wrapper_0/readReg2]
  connect_bd_net -net xlslice_2_Dout  [get_bd_pins xlslice_2/Dout] \
  [get_bd_pins reg_file_wrapper_0/writeReg]
  connect_bd_net -net xlslice_3_Dout  [get_bd_pins xlslice_3/Dout] \
  [get_bd_pins alu_control_wrapper_0/f7]
  connect_bd_net -net xlslice_4_Dout  [get_bd_pins xlslice_4/Dout] \
  [get_bd_pins alu_control_wrapper_0/f3]

  # Create address segments


  # Restore current instance
  current_bd_instance $oldCurInst

  validate_bd_design
  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


