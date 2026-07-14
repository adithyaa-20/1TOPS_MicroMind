class c_154_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_154_5;
    c_154_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1x1xxx0x1x01zxxx11zxzxzz01x000xxxzzxzxxxzxxzxzxxzzxxxzzzzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
