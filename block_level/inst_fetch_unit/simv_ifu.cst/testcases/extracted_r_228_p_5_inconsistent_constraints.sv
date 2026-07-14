class c_228_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_228_5;
    c_228_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx10000xzx0z001xx01zz1x110z10xzzxzzzxxzxxzzzxxzxzxxzzxxxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
