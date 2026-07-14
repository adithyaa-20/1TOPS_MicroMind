class c_351_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_351_5;
    c_351_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11xz0x0000x00x0z100x1xz110zx1x0xxzzxzzzzzxxzxxxzxxxzxzzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
