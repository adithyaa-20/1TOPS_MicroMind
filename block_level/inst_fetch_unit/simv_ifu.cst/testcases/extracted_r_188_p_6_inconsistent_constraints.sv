class c_188_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_188_6;
    c_188_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx0zz1zzzx0x0zx110z0x1z0x0010xxxzzzzxzzxxxxxzzzxxxzxzxzzxxzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
