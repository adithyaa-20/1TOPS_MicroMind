class c_321_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_321_5;
    c_321_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x010xzzz11zzz1xz00x001110x1z0110zxxzxzzxxzzzzzxxxxzzzxzxxxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
