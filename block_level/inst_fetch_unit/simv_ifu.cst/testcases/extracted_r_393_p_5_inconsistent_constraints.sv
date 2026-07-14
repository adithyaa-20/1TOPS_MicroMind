class c_393_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_393_5;
    c_393_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0xzzx1zx1z0zzxxx1xxx10zz1zzx0xxxxzzzzxxzxxxzxxxxzxxzxzzxzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
