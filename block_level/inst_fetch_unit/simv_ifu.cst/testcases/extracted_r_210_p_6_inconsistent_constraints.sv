class c_210_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_210_6;
    c_210_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zzxzzx11xz0xx1zzzx1zzz010zx0zxxzzxzzxxxxxxxxxxzzxxxxzzxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
