class c_33_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_33_5;
    c_33_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx1xx1zz0zxxzzzxx010xz010zz01xxzzzxxxzxxxxxzzxxxxxzzzxzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
