class c_198_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_198_6;
    c_198_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0xz111zx1xx0x1011xx0zx010xzz1zxxxxxzxxzzxzzzzxzxzxzzxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
