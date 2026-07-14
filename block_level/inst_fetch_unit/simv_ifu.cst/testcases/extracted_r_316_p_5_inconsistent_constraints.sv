class c_316_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_316_5;
    c_316_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z101xxx1xx1xz000z1zzxz1x10zxz1zxzzxzzzxzzxxxxxzxxzxxzzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
