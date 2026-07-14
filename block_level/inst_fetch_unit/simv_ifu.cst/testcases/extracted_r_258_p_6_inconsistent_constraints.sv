class c_258_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_258_6;
    c_258_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111z0z0zx11zxxx01x1x10xz10zz1x1zxzzzzzzxzxxzzxzxzxxxxxxxxzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
