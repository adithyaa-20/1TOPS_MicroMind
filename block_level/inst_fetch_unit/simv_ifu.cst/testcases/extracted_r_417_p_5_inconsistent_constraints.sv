class c_417_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_417_5;
    c_417_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxz0xxxxx0x1010x1101z0xxzx1z10zxzxxzzxzxxxxxzzxxxzxzzxxxxxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
