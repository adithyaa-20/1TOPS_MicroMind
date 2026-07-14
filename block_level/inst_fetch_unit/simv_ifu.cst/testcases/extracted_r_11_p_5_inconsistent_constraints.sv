class c_11_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_11_5;
    c_11_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01110x11z1001z000zz00xx1zz1xzzzzzxzxxzxzxxzzzzzxxzzzzxzzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
