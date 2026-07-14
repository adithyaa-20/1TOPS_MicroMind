class c_192_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_192_5;
    c_192_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0011x10zxz0xzz0xzx1z10x0x0x0011zzxzxzxzzxzxxxzzzxzzzzzxxzxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
