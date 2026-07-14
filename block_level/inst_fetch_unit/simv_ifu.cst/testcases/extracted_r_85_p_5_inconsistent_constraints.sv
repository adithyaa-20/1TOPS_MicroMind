class c_85_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_85_5;
    c_85_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxx1z101xzxx101z0zx10z101xz0xx1zxzxxzzxxxxzxzzzzzzxzxzxxxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
