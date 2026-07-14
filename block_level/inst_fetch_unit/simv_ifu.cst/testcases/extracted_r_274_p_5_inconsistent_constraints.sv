class c_274_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_274_5;
    c_274_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x01z10x1x01xzx0zxzzxxxzz01x0zxzzzxzzzzxzxzzzxzxxzxxzzzxxzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
