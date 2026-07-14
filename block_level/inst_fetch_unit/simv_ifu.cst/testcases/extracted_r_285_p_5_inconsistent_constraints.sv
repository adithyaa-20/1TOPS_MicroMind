class c_285_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_285_5;
    c_285_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z11zx1zx111x00x1010111xzxxz0xxzxxxxxxxzzxxzzxxxzxxzxxzzzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
