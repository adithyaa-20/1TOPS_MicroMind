class c_48_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_48_5;
    c_48_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11zx0100x111101xxx0x010x0xzxzxx1xxzxzxxzxzxzzxxzxzzxxxzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
