class c_150_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_150_5;
    c_150_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z01z0z1zz01110zz0z1xxx11z00z00zxzxzxzzxzxzzzzzxzzxxzxxzzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
