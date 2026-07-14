class c_311_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_311_5;
    c_311_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z11xz11x10xz101xz110zx10xzzxz1zxzzzzzzzzzxxzxxzzzzzzzzzzxzxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
