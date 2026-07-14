class c_98_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_98_6;
    c_98_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00000z11zzz1x0zxz00x111z0x0zxzzxzxxxxzxzxxxxxzxzzzzxzzxzxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
