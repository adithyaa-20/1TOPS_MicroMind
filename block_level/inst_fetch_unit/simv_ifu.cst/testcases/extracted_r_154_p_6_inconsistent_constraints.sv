class c_154_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_154_6;
    c_154_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1x0x0zz1xzzx1z110x1x01x0x1zx0xxzxxzzzzzxxxxzxzxzzxxzxzzzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
