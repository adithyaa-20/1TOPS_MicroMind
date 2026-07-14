class c_427_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_427_5;
    c_427_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xxz0xzz01z0x1z1z1xzzxzxxzzz1xxzzxxzxzzzzxxzzzxzzxxxxzzxzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
