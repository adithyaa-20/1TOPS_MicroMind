class c_277_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_277_5;
    c_277_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x11z1xz0x0x00xzx0xzzx100z11z00xxxzxzzxzxxzzxxxxzzxxxzxzzzzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
