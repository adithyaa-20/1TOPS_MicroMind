class c_232_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_232_6;
    c_232_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01001xx0111zxxxz100010xz01zz1x0xxxxxzxzxxxzzxxxxxzxzxxzxxzzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
