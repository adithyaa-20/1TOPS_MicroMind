class c_232_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_232_5;
    c_232_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "110z10xzz1000zxx1z1x0z110xzzzxzzzzzzxxxxxxxxxzzxzxzzzzxxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
