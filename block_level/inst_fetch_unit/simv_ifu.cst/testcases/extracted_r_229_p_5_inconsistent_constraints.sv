class c_229_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_229_5;
    c_229_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z001xzx00zx0xzz1zz0zzz0zzxx0xxxxxxzzxzxxxzxxzxzxzxzzxxzxzxzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
