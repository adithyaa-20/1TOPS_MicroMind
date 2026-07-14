class c_368_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_368_5;
    c_368_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxx0z0z1000111xx0100xxx1xx10xz1xzzxzzzzzzxxzzxzzzxxxxzxzxxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
