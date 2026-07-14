class c_122_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_122_5;
    c_122_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00x0zx1x0zxxz1zzxzz11zx0xz1xzxzxzxzzxxzzzxxzxxzzzxzxxzzzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
