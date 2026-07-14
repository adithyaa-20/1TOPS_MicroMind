class c_126_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_126_5;
    c_126_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx1z0x01zx00xzzz0xz110zxzzx1xz0xxzzzxzxzxxzxzzzzxzzxxxxzxxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
