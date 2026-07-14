class c_88_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_88_6;
    c_88_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx1zzx0zz1101z0x01x010z100100zxzzxxzxzxxzxzxxzzzxzxxxzzzxxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
