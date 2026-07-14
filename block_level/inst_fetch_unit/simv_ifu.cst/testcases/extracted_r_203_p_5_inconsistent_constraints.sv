class c_203_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_203_5;
    c_203_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx1z1x10xz1000011zzz0000xx0x01xxxzxxxzxzzxxzxzzzzxzxxzzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
