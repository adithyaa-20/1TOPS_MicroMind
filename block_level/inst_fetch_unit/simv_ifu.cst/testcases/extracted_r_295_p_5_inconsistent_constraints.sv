class c_295_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_295_5;
    c_295_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x101xx0xzx1xz11xz1z11zz1z1xzz0zxzxzxxzzxzxzzxzxzxxzxxxxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
