class c_195_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_195_5;
    c_195_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx1z001z01zz0xzzz100xzz01111xz0zxxzzzzxxzxxzzzzxxxzxxxxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
