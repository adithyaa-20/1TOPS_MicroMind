class c_421_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_421_5;
    c_421_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz101x1zx0xzzz0zzzxx11101x0z10zxxzxxzzzxzzxzzzzzxxxxxzzxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
