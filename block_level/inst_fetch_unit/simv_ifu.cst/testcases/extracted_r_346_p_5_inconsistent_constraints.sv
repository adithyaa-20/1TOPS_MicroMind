class c_346_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_346_5;
    c_346_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z010zz01x1zxzxx00x0xx001x1zz1011zxxxxzxxxxzzxxzxzxzzzxzzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
