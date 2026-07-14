class c_56_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_56_6;
    c_56_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xx1zzzx10z0zxx100x0xz10101x1zzxxxxzzxxxzxxzxxzxxzzxxxxxzxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
