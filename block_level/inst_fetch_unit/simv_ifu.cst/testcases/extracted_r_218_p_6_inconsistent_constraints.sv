class c_218_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_218_6;
    c_218_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00x1z1x1xzzx1x1z110x111x000zzzzxzxxzxzxzzxxxzzxzxzxzzzxxzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
