class c_444_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_444_5;
    c_444_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x0zz0010100z10zxz0z1x0xzx1110x1zxzxzxxxxzxzzzzzxzzxxxxzzzzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
