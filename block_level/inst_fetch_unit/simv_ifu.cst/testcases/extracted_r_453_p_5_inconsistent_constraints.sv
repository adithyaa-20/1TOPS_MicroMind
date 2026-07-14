class c_453_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_453_5;
    c_453_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z100xxz00zxx110x0zx0z11z1zzxz1xxxxxxxzzzzxzxzzxzzxxzzzzxzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
