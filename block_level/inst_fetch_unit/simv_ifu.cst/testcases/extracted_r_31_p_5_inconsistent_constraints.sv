class c_31_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_31_5;
    c_31_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "000x1xzz0x0zzzz0xz11011x0z1zzxzxzzzxzzzxzxzxzxzzzxxzzxxzzzzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
