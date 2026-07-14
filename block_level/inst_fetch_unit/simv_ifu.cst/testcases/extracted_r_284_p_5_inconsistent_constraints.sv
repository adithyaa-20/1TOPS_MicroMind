class c_284_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_284_5;
    c_284_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xx1z1xz10z1110110zz1xz0x0zzzx11xxxzxxxzzzzzxzzzxzzzxzzxxzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
