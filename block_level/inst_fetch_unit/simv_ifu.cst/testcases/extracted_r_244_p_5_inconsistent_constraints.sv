class c_244_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_244_5;
    c_244_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001x0x1xxxx0110zz1xz01001xzxxzzxzxzxzzzzzzzxxxxxzxxxxxxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
