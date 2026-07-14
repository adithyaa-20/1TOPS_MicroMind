class c_181_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_181_5;
    c_181_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zxxz0100z00xz001zx0010zx10x1zz0zzzxxxxzzxzxzzzxzzxzzxxxxzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
