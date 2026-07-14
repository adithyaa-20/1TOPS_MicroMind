class c_157_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_157_5;
    c_157_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z101zx1x11z10z110z1z1z10x1z1xxxzxzzzxzzzxzxzzzzxzzzzzxxxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
