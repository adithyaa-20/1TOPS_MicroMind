class c_22_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_22_6;
    c_22_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x1x00zzxzxx1x1010zx0z0x11zz0xxzzxxxxxxxxzxzxzzzzxzzxxxxxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
