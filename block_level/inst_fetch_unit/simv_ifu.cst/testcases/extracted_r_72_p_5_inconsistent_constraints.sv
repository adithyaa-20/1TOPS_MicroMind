class c_72_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_72_5;
    c_72_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x00zx00z1z11z01z01x111x1011xz1x0zxzzxxzzzxzxxzxzxxxzzxxzxzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
