class c_58_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_58_6;
    c_58_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xxzz01100x1zx0100zzx0101xxxzz0zzzzzxxxxzzxxxzzxzzxzxzzzzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
