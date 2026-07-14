class c_160_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_160_5;
    c_160_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x00x10zx0xx00xx0xzx111xz10z1xzxzxxzzzzxxxzxzzxzxxxzxzzzxzzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
