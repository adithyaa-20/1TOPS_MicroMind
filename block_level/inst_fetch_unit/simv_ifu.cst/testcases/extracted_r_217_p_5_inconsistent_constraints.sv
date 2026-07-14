class c_217_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_217_5;
    c_217_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx1010x1x11x110z1xx0xx01000zx1xxzzxzzzxxxxzxzxxzzxxxxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
